# DataAPIGuard plugin

<kbd><b>English</b></kbd> [<kbd>日本語</kbd>](README.ja.md)

DataAPIGuard is a plugin that allows only authenticated users to use the Movable Type Data API. Unauthenticated requests can use only the authentication endpoints.

The Data API has many endpoints that can be used without authentication, such as the list of published entries. If only authenticated users use the Data API in your environment, closing these endpoints reduces what third parties can reach from the outside.

This plugin does not fix individual vulnerabilities. Please continue to apply Movable Type updates separately.

## Behavior

By default, unauthenticated requests can use only the following five endpoints.

| ID | Endpoint | Purpose |
| --- | --- | --- |
| `authorize` | `GET /authorization` | Sign-in page |
| `authenticate` | `POST /authentication` | Sign in |
| `get_token` | `POST /token` | Issue an access token |
| `revoke_authentication` | `DELETE /authentication` | Sign out |
| `revoke_token` | `DELETE /token` | Revoke an access token |

* Unauthenticated requests to any other endpoint receive `401 Unauthorized`. This is the same response that Movable Type returns for endpoints that require authentication.
* The behavior of authenticated requests does not change. Movable Type still checks permissions as usual.
* The restriction also applies to endpoints added by other plugins, and to requests made through applications that inherit from the Data API, such as the [DataAPIProxy plugin](https://github.com/m-logic/mt-plugin-dataapi-proxy).
* The responses to `/version`, which returns the API version number, and to the `OPTIONS` method do not change.
* The plugin does not affect the admin screen (`mt.cgi`).
* The plugin does not modify any Movable Type files. Removing the plugin restores the original behavior.

## Settings

To change the behavior, open the system-level Plugins screen and go to the settings of DataAPIGuard. Only system administrators can change the settings. Changes take effect as soon as you save them, and no restart is required.

| Setting | Description |
| --- | --- |
| Unauthenticated requests | Select "Allow only the authentication endpoints" (default), "Do not restrict" or "Restrict all endpoints". "Do not restrict" restores the default behavior of Movable Type. |
| Additional endpoints | Enter the IDs of the endpoints that unauthenticated requests can also use, separated by commas, spaces or line breaks. Example: `list_entries, get_entry` |

Unauthenticated requests can use the additional endpoints with the default behavior of Movable Type. Specify only the endpoints that you need.

### Examples of additional endpoints

| Purpose | IDs to specify |
| --- | --- |
| List of published entries, and individual entries | `list_entries, get_entry` |
| List of published content data, and individual content data | `list_content_data, get_content_data` |
| Site search | `search` |
| List of categories | `list_categories` |
| List of endpoints (`/endpoints`) | `list_endpoints` |

To combine several purposes, list the IDs together, as in `list_entries, get_entry, search`.

* Enter each ID exactly, including upper and lower case. No error is shown for an ID that does not exist.
* Endpoints for which Movable Type itself requires authentication, such as creating an entry (`create_entry`), remain unavailable to unauthenticated requests even if you specify them.

### Restrict all endpoints

This option returns `401 Unauthorized` for all unauthenticated requests, including those to the authentication endpoints. Unauthenticated requests can use only the endpoints specified in "Additional endpoints". Select this option if, for example, you use the Data API only through the DataAPIProxy plugin and do not use `mt-data-api.cgi` directly.

* Signing in and reissuing access tokens through `mt-data-api.cgi` are no longer possible. If you need them, specify `authenticate` or `get_token` in "Additional endpoints".
* Access tokens that have already been issued can be used until they expire.
* Users who are signed in to the admin screen can continue to use the DataAPIProxy plugin.

### Configuration directives (optional)

If you add the following directives to `mt-config.cgi`, their values are used for the corresponding settings, which can then no longer be changed on the settings screen. Use them when you want to lock the settings. Without them, the values on the settings screen are used.

    # 1: Do not restrict / 0: Allow only the authentication endpoints / none: Restrict all endpoints
    DataAPIGuardAllowAnonymous 0

    # Additional endpoints
    DataAPIGuardAnonymousEndpoints list_entries, get_entry

## Notes

* Anything that calls the Data API without authentication, such as a site search that uses JavaScript on public pages, will stop working. Before installing the plugin, check your web server's access log for requests to `mt-data-api.cgi`.
* If you do not use the Data API at all, denying access to `mt-data-api.cgi` on the web server is a more reliable measure.

## Tested versions

* 6.8.8
* 7.906.5
* 8.0.13
* 8.8.9
* 9.0.13
* 9.3.3

Use together with the DataAPIProxy plugin has been tested on 7.906.5, 8.0.13, 8.8.9, 9.0.13 and 9.3.3.

## Installation

Place `plugins/DataAPIGuard` in the `plugins` directory of Movable Type. If you run Movable Type with PSGI, restart the process.

## License

This plugin is released under the MIT License. See [LICENSE](LICENSE) for details.

Copyright © 2026 M-Logic, Inc.
