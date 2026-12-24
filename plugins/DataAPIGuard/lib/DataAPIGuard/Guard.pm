package DataAPIGuard::Guard;

use strict;
use warnings;
use Scalar::Util qw( refaddr );

our $Installed;

my @AUTH_ENDPOINTS = qw( authorize authenticate get_token revoke_authentication revoke_token );

my %Protected;

sub install {
    my ( $cb, $app ) = @_;
    return 1 if $Installed;
    return 1 unless ref $app && $app->isa('MT::App::DataAPI');

    my $find = MT::App::DataAPI->can('find_endpoint_by_path');
    if ( !$find ) {
        _log('MT::App::DataAPI::find_endpoint_by_path is not found. Anonymous access is NOT restricted.');
        return 1;
    }

    no warnings qw( redefine once );
    *MT::App::DataAPI::find_endpoint_by_path = sub {
        return $find->(@_) unless wantarray;
        my @found = $find->(@_);

        $found[0] = _protect( $found[0] ) if @found == 2 && ref $found[0] eq 'HASH';
        return @found;
    };
    return $Installed = 1;
}

sub _protect {
    my ($endpoint) = @_;
    return $endpoint if $endpoint->{requires_login};

    my ( $access, $extra );
    eval { require DataAPIGuard::Config; ( $access, $extra ) = DataAPIGuard::Config::current(); 1 }
        or ( $access, $extra ) = ( 'auth_only', '' );
    return $endpoint if allowed( $endpoint->{id}, $access, $extra );

    my $entry = $Protected{ refaddr $endpoint } ||= [ $endpoint, { %$endpoint, requires_login => 1 } ];
    return $entry->[1];
}

sub allowed {
    my ( $id, $access, $extra ) = @_;
    $access = 'auth_only' if !defined $access || ref $access;
    return 1 if $access eq 'allow';
    return 0 if !defined $id || ref $id;
    my @open = grep {length} split /[\s,]+/, defined $extra && !ref $extra ? $extra : '';
    push @open, @AUTH_ENDPOINTS if $access ne 'deny';
    return scalar( grep { $_ eq $id } @open ) ? 1 : 0;
}

sub _log {
    my ($message) = @_;
    eval {
        require MT::Log;
        MT->log( { message => "DataAPIGuard: $message", level => MT::Log::ERROR(), class => 'plugin', category => 'dataapi_guard' } );
        1;
    } or warn "DataAPIGuard: $message\n";
    return;
}

1;
