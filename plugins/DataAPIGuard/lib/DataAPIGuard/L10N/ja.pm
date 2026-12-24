package DataAPIGuard::L10N::ja;

use strict;
use warnings;
use utf8;
use base 'DataAPIGuard::L10N::en_us';

our %Lexicon = (
    'Allows only authenticated users to use the Data API. Unauthenticated requests can use only the authentication endpoints.' =>
        'Data API を認証したユーザーだけが使えるようにします。未認証のリクエストには、認証に関するエンドポイントだけを許可します。',
    'Unauthenticated requests' => '未認証のリクエスト',
    'Allow only the authentication endpoints (sign-in, sign-out and access tokens)' =>
        '認証に関するエンドポイントだけを許可する（サインイン、サインアウト、アクセストークン）',
    'Do not restrict (default behavior of Movable Type)' => '制限しない（Movable Type の既定の動作）',
    'Restrict all endpoints (except the additional endpoints)' => 'すべて制限する（追加で許可するエンドポイントを除く）',
    'Additional endpoints' => '追加で許可するエンドポイント',
    'IDs of the endpoints that unauthenticated requests can also use, separated by commas, spaces or line breaks. Example: list_entries, get_entry' =>
        '未認証のリクエストにも許可するエンドポイントの ID を、カンマ、空白、改行のいずれかで区切って入力します。例: list_entries, get_entry',
    'This setting is specified by [_1] in mt-config.cgi and cannot be changed here.' =>
        'この設定は mt-config.cgi の [_1] で指定されているため、ここでは変更できません。',
);

1;
