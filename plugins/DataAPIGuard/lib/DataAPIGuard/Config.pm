package DataAPIGuard::Config;

use strict;
use warnings;

my $PLUGIN = 'DataAPIGuard';

my %DIRECTIVE = (
    anonymous_access    => 'DataAPIGuardAllowAnonymous',
    anonymous_endpoints => 'DataAPIGuardAnonymousEndpoints',
);

sub _readonly { MT->config->is_readonly( $DIRECTIVE{ $_[0] } ) ? 1 : 0 }

sub _stored {
    my ($key) = @_;
    my $plugin = MT->component($PLUGIN) or die "$PLUGIN is not loaded";
    return $plugin->get_config_value( $key, 'system' );
}

sub current {
    my $cfg = MT->config;
    my $access
        = _readonly('anonymous_access')
        ? directive_access( $cfg->DataAPIGuardAllowAnonymous )
        : normalize_access( _stored('anonymous_access') );
    my $extra = _readonly('anonymous_endpoints') ? $cfg->DataAPIGuardAnonymousEndpoints : _stored('anonymous_endpoints');
    return ( $access, normalize_endpoints($extra) );
}

sub normalize_access {
    my ($value) = @_;
    return defined $value && !ref $value && $value =~ /\A(?:allow|deny)\z/ ? $value : 'auth_only';
}

sub directive_access {
    my ($value) = @_;
    return 'auth_only' if !defined $value || ref $value;
    return $value eq '1' ? 'allow' : lc $value eq 'none' ? 'deny' : 'auth_only';
}

sub normalize_endpoints {
    my ($value) = @_;
    return '' if !defined $value || ref $value;
    my %seen;
    return join ', ', grep { length && !$seen{$_}++ } split /[\s,]+/, $value;
}

sub template {
    my ( $plugin, $param ) = @_;
    my $cfg = MT->config;

    my $access_ro = _readonly('anonymous_access');
    $param->{guard_access_readonly} = $access_ro;
    $param->{guard_access_stored}   = normalize_access( $param->{anonymous_access} );
    my $access = $access_ro ? directive_access( $cfg->DataAPIGuardAllowAnonymous ) : $param->{guard_access_stored};
    $param->{"guard_access_$_"} = $access eq $_ ? 1 : 0 for qw( auth_only allow deny );

    my $endpoints_ro = _readonly('anonymous_endpoints');
    $param->{guard_endpoints_readonly} = $endpoints_ro;
    $param->{guard_endpoints_stored}   = normalize_endpoints( $param->{anonymous_endpoints} );
    $param->{guard_endpoints}          = $endpoints_ro ? normalize_endpoints( $cfg->DataAPIGuardAnonymousEndpoints ) : $param->{guard_endpoints_stored};

    return $plugin->load_tmpl( MT->version_number < 7 ? 'system_config_mt6.tmpl' : 'system_config.tmpl' );
}

sub save_filter {
    my ( $cb, $plugin, $data, $scope ) = @_;
    $data->{anonymous_access}    = normalize_access( $data->{anonymous_access} );
    $data->{anonymous_endpoints} = normalize_endpoints( $data->{anonymous_endpoints} );
    return 1;
}

1;
