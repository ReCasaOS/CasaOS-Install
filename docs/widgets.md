# API widgets

An **API widget** is a card of the dashboard that the box fills by reading an address you choose. Anything that answers JSON over HTTP can be one: an app on the box, a device on your network, a public API. You write no code and install nothing. They exist since release `v0.5.209`.

New to them? The walk-through at [recasaos.org/build](https://recasaos.org/build/) shows the dialog step by step. This page is the reference: what the box sends, what it refuses, what a recipe may hold and how each value is shown.

A widget has two halves:

- the **recipe**: the request (path, headers, query parameters, basic authentication) and the layout (rows, formats, colour rules). It can be exported and shared.
- what stays on the box: the **base address** and the **secrets** (keys, tokens, passwords). Neither is ever part of a recipe.

Only the administrator sees and manages API widgets.

## Make one

1. **Settings**, then **API widgets**, **Configure**, **Add a widget**.
2. Give a name, a base address (`http://192.168.1.20:2283`) and a path (`/api/server/statistics`). Add headers, query parameters or basic authentication if the address asks for them.
3. Press **Test**. The box reads the address once and shows the answer as a tree. Nothing is saved.
4. Click the values to keep. Each click adds a row. On a list, choose **One row per item**, or its count. For each row, pick a format, a unit, a bar and up to three colour rules.
5. **Save**. The card appears on the home page.

The cards show on both home pages, and are shown, hidden and ordered with the built-in ones: in **Widget settings** on the classic dashboard, in the **Customize** window on the new one. On the new dashboard an API widget can also be a chip in the top bar, with its name and its first value.

## What the box sends

The box itself reads the address, not your browser. One read is one request:

- `GET`, and nothing else. A widget cannot change anything on the service it reads.
- The address is the base address followed by the recipe's path and query parameters.
- The answer must come within 5 seconds, with a status from 200 to 299, and hold one JSON value of 256 KiB at most.
- A redirect is not followed: a key never goes to another address than the one written. No proxy is used.
- The box sends `User-Agent: recasaos-widget/1` and `Accept: application/json`. A header of the recipe with the same name replaces it. `Host`, `Connection`, `Content-Length` and `Transfer-Encoding` cannot be set.
- With basic authentication and an `Authorization` header in the same recipe, the header wins.

### When it reads

The box reads a widget when a dashboard asks for its card, and keeps the card for the time the recipe says (`refresh`, 60 to 3600 seconds, 300 when it says nothing). With no dashboard open, nothing is read. A read that failed is kept 60 seconds, then tried again when the card is next asked for.

### The base address

| Rule | |
|---|---|
| Scheme | `http://` or `https://`. |
| Shape | A host, an optional port, an optional path in front (`https://nas.lan/sonarr`). No user, password, query or fragment. 2048 characters at most. |
| Refused | `localhost` and any name ending in `.localhost`; the box's loopback (`127.0.0.1`, `::1`, `0.0.0.0`); link-local addresses (`169.254.x.x`, `fe80::…`); multicast and broadcast. |
| Allowed | Everything else: your local network, a Tailscale address, a container's address, a public API. |

A name is judged on the address it resolves to, at every read: a name that leads to the loopback is refused like the address itself. To read an app that runs on the box, use the box's address on the network (`http://192.168.1.10:8080`), not `localhost`.

**Accept a self-signed certificate** turns the check of the certificate off for that widget: the box then accepts any certificate, whoever presents it. Keep it for a service of your own network.

### The path

The path starts with `/` and holds no scheme, host, query, fragment, `//`, `..` or `\`. It is written percent-encoded: a space is `%20`, an accented letter its UTF-8 bytes. Query parameters go in their own list, not in the path.

## Secrets

A value that must stay private is an **input**: the recipe names it, the box asks for it, and it is stored on the box only.

- The box decides for some names: a header or a query parameter whose name contains `auth`, `cookie`, `key`, `token`, `secret`, `pass` or `appid` must be an input, and so must the password of basic authentication. A recipe that writes one as a fixed text is refused.
- A secret is never shown again and never sent back to the browser: the list of widgets only says whether each input is filled. It is not logged, and no error message quotes it, the address, a header or the answer.
- Editing a widget, a secret field left empty keeps the saved secret, as long as the request stays the same. The **request** is the base address, the certificate setting, the path, the query parameters, the headers and basic authentication. Change any of them and every secret must be typed again: a saved secret is never sent to another address, or in another request, than the one it was typed for. A change of the name, the rows, the formats, the rules or the interval asks for nothing.
- A secret is 4 KiB at most, without a line break.

The widgets and their secrets are in `/var/lib/casaos/api_widgets.json`, owned by root and readable by root only. The box backup carries that file. If the file is edited by hand and no longer valid, the box shows no widget, leaves the file as it is and sets it aside as `api_widgets.json.broken` before it writes a new one.

## Share a recipe

**Export** downloads `<name>.recasaos-widget.json`: the recipe, without the base address and without any secret. Before the download, the dialog lists the fixed texts the file holds (path, header and parameter values, the address example), so that you can check none is a key or a password.

**Import a recipe** reads such a file. The dialog shows what the recipe will send, then asks for the base address and each secret. Nothing is sent before you press **Test**.

## The recipe

A recipe is one JSON object of 16 KiB at most. This one is an illustration (the service and its fields are made up):

```json
{
  "recasaos_widget": 1,
  "name": "Downloads",
  "icon": "media-outline",
  "path": "/api/v3/queue",
  "query": { "pageSize": "5" },
  "headers": { "X-Api-Key": { "input": "api_key" } },
  "inputs": [{ "id": "api_key", "label": "API key" }],
  "base_hint": "http://IP:8989",
  "layout": "rows",
  "rows": [
    { "label": "In the queue", "value": "/totalRecords", "format": "number" },
    { "label": "Disk used", "value": "/disk/usedShare", "format": "ratio", "bar": true,
      "rules": [{ "op": "gt", "to": 0.9, "level": "danger" }] },
    { "each": "/records", "label": "/title", "value": "/timeLeft", "format": "duration", "limit": 3 }
  ],
  "status": {
    "value": "/status",
    "rules": [
      { "op": "eq", "to": "ok", "level": "ok" },
      { "op": "ne", "to": "ok", "level": "danger", "text": "Down" }
    ]
  },
  "refresh": 300
}
```

| Field | Rule |
|---|---|
| `recasaos_widget` | `1`. A reader refuses a number it does not know. |
| `name` | 1 to 40 characters: the title of the card. |
| `icon` | optional, a name of the dashboard's own list of icons; another name gives the default icon. |
| `path` | see *The path*. |
| `query` | optional, at most 8 parameters. Each value is a fixed text, or `{"input": "<id>"}`. |
| `headers` | optional, at most 8, no name twice whatever its case. Each value is a fixed text, or `{"input": "<id>"}`. |
| `basic` | optional: `{"user": …, "password": …}`, each a fixed text or an input; the password is always an input. |
| `inputs` | optional, at most 8: `{"id", "label"}`. The id is `[a-z][a-z0-9_]{0,31}`, none twice; the label, 1 to 40 characters, is what the dialog asks for. |
| `base_hint` | optional, at most 120 characters: an example of address, shown to whoever imports the recipe. |
| `layout` | `rows` (at most 8 rows; the default) or `figures` (large figures, at most 4). |
| `rows` | at least one. See below. |
| `status` | optional: the chip at the top of the card. `value`, `format`, `unit` and `rules`, as in a row. |
| `refresh` | 60 to 3600 seconds; 300 when left out. |

The file is data, and the box trusts it only as far as it checks it: a field that is not in the table is an error, a key written twice is an error, a key spelled with other letters is an error, and no text may hold a control character. The message of a refusal names the field.

### Rows

A value is found by a [JSON Pointer](https://www.rfc-editor.org/rfc/rfc6901) in the answer: `/disk/used`, `/items/0/name`, and the empty text for the whole answer. The dialog writes the pointer when you click a value.

| Field | Rule |
|---|---|
| `label` | a text of 1 to 40 characters. In a row with `each`: a pointer inside each item. |
| `value` | a pointer in the answer. In a row with `each`: a pointer inside each item. |
| `each` | optional: a pointer to a list. The row then becomes one row per item of the list. |
| `limit` | only with `each`, and then required: 1 to 8 items shown. |
| `format` | see *Formats*. Left out, it is `text`. |
| `unit` | optional, at most 12 characters, written after a text or a number. |
| `bar` | optional, `true` to draw a bar from 0 to 100 under the value; only with the format `percent` or `ratio`. |
| `rules` | optional, at most 3. See *Colour rules*. |

The card never holds more rows than its layout allows. Rows left out, and the items of a list past its `limit`, are counted, and the card says how many are left.

### Formats

| `format` | Reads | Shows |
|---|---|---|
| `text` | a text, a number, `true` or `false` | as it is, on one line, cut at 40 characters |
| `number` | a number, or a text that writes one | the number, in the reader's language |
| `bytes` | a number of bytes | a size, counted in multiples of 1024 (`1.5 GB`) |
| `percent` | a number from 0 to 100 | a percentage |
| `ratio` | a number from 0 to 1 | a percentage (`0.42` is 42 %) |
| `duration` | a number of seconds | the two largest units (`1 day 1 hr`) |
| `date` | an ISO 8601 date (`2026-11-28T10:00:00Z`, `2026-11-28T10:00:00`, `2026-11-28`) or Unix seconds | how long ago, or in how long |
| `count` | a list | the number of its items |

A value that is absent, or that the format cannot read (a text where a number is expected, an object, a list anywhere but in `count`), is shown as `—`. Nothing in an answer is an error.

### Colour rules

A rule is `{"op", "to", "level", "text"}`. It gives a colour to a row, or to the status chip, when it is true.

| Field | Rule |
|---|---|
| `op` | `eq` (is), `ne` (is not), `lt` (is below), `gt` (is above). |
| `to` | a number, a text, `true`, `false` or `null`. `lt` and `gt` need a number. |
| `level` | `ok` (green), `info` (blue), `warning` (orange), `danger` (red). |
| `text` | optional, at most 40 characters: shown in place of the value when the rule is true. |

- The rules are tried in order and the first true one wins.
- A rule compares the value **as it was read**, not as it is shown: on a `ratio`, compare to `0.9`, not to `90`. On a `count`, it compares the number of items.
- A text that writes a number compares as that number.
- A rule does not run on an absent field: `ne` is not true of a value that is not there. A field that is present and `null` is compared (`{"op": "eq", "to": null}`).

## Limits

| | |
|---|---|
| Widgets on a box | 12 |
| Recipe | 16 KiB |
| Answer of the address | 256 KiB, within 5 seconds |
| Interval between two reads | 60 to 3600 seconds |
| A failed read is kept | 60 seconds |
| Inputs, headers, query parameters | 8 of each |
| Rows | 8 (`rows`), 4 (`figures`) |
| Colour rules | 3 per row, 3 on the status |
| A displayed text | 40 characters |

## When a read fails

The card is shown as unavailable, and the list in **Settings → API widgets** says why (**Last read failed**). The reasons:

| Message | Cause |
|---|---|
| `the address answered <status>` | a status outside 200 to 299; a redirect (301, 302) is one of them. |
| `no answer in time` | more than 5 seconds. |
| `the name was not found` | the host name does not resolve from the box. |
| `connection refused`, `no route to host` | nothing listens there, or the box cannot reach it. |
| `the certificate is not trusted` | an HTTPS certificate the box cannot check; see *Accept a self-signed certificate*. |
| `the answer is not JSON`, `the answer holds data after the JSON value` | the address answers something else, often an HTML sign-in page. |
| `the answer is over 256 KiB` | ask the service for less (a page size in the query). |
| `refused: localhost is the box itself; use the box's address on the network` | see *The base address*. |
| `refused: this name leads to the box's loopback or a link-local address; use the box's address on the network` | the same, for a name or an address. |
| `the address could not be read` | any other failure. |

## The routes

For a script. All are under `/v1/sys`, for the administrator. The routes that write a widget, or make the box read an address, take the access token in the `Authorization` header only. A refusal is a 400 whose `message` says what is refused; an id no widget has is a 404.

| Route | Does |
|---|---|
| `GET /widgets` | the list: for each widget its `id`, `base`, `insecure_tls`, `recipe`, `inputs_set` (whether each input is filled) and `error` (why the last read failed). No secret. |
| `POST /widgets` | creates one from `{"base", "insecure_tls", "recipe", "secrets"}`; `secrets` is `{"<input id>": "<value>"}` and every input must be filled. |
| `PUT /widgets/<id>` | replaces one. An input left out keeps its secret while the request stays the same; when it does not, the 400 carries `data: {"secrets_again": true}`. |
| `DELETE /widgets/<id>` | removes the widget, its secrets and its card. |
| `GET /widgets/<id>/card` | the card, read by the box and kept as said above. A failed read is still a 200: the card's `error` says why. |
| `POST /widgets/test` | reads the address of the same body as a creation, plus an optional `"id"` to reuse that widget's saved secrets, and answers `{"response", "card"}`. The recipe may have no row yet. Nothing is written. |
| `POST /widgets/preview` | the card that `{"recipe", "response"}` makes, from an answer already read. The box sends nothing. |
