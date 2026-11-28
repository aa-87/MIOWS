# Template context contracts

Separate trusted templates, application state and untrusted request values. HTML escaping alone does not make the context safe.

## A list page contract

Template name: contacts (templates/contacts.html). Owner: application routine. Response type: text/html.

| Path | M representation | Meaning |
| --- | --- | --- |
| title | DATA("title") | Trusted page heading |
| count | DATA("count") | Nonnegative record count |
| items | DATA("items",1,"id") etc. | Contiguous 1-based list of objects |
| items.id | Numeric validated ID | Path segment |
| items.name | Bounded validated text | Escaped display text |
| items.note | Bounded validated text | Escaped display text |
| items absent | No items subscript | Empty result |

```mumps
N DATA,ERR
S DATA("title")="Contacts",DATA("count")=2
S DATA("items",1,"id")=1,DATA("items",1,"name")="Ada",DATA("items",1,"note")="Example"
S DATA("items",2,"id")=2,DATA("items",2,"name")="Grace",DATA("items",2,"note")="Example"
D RENDER^MIO(.DEV,.CONF,.CTX,"contacts",.DATA,.ERR)
```

```mustache
<h1>{{title}}</h1>
<p>{{count}} contacts</p>
<ul>
{{#items}}
  <li><a href="/contacts/{{id}}">{{name}}</a> — {{note}}</li>
{{/items}}
</ul>
{{^items}}<p>No contacts found.</p>{{/items}}
```

The synthetic example shows shape only. It is not a complete contacts application. For runnable code, see [contacts](../examples/contacts/README.md) and [blog](../examples/blog/README.md).

## Security rules

- Template names, partial names, template text, partial maps, reference roots and lambda entryrefs must be application-owned. Do not select them directly from request data or allow users to write files under templates/.
- The engine's ISLAM^MIOTPL detects trimmed values beginning with two dollar signs. LAMCALL0/LAMCALL2 evaluate M expressions. Reject user-controlled callable-looking values before rendering, including nested fields, even when using escaped interpolation. For a conservative educational pattern see VALID^EXHELP, which rejects any dollar sign. Do not copy that restrictive policy blindly to applications needing literal dollar signs: design and test a safe rendering policy first.
- Use escaped double braces for text and quoted HTML attributes. Never interpolate untrusted text into script/style code, event handlers, raw HTML or arbitrary URL schemes. For path interpolation validate the segment (e.g. a canonical numeric ID).
- Use explicit bounded data shapes; no raw REQ/CTX/global dumps into DATA. Never pass API keys, JWTs, authorization headers, internal file paths or patient data to the renderer.
- Missing optional values and empty lists should have defined presentation. Use inverted sections for empty states. Use Mustache features from MIOTPL.md; do not invent Handlebars helpers.
- Keep CONF("templates","root") and CONF("server","templateDir") aligned. The default named template extension is .html. File-backed partials in the examples use explicit filenames. Cold-cache named files compile on demand; a warm compiled cache is not automatic file watching.

## Output and tests

RENDER^MIO returns a bounded HTML response or sends generic HTTP 500. It assembles reference output up to its configured byte limit (default 900000); larger pages require the advanced streaming design. The pure engine APIs RENDER^MIOTPL, RENDERANY^MIOTPL and RENDERREF^MIOTPL are distinct; see [MIOTPL.md](MIOTPL.md).

Test representative context, absent items, escaped markup, rejected callable-looking inputs, missing template behavior and oversize output. Verify both scalar/reference fixture paths where applicable. Use the existing MIOAPIT and MIOTPLT patterns; never execute malicious lambda input as a demonstration. Test validation without executing it.
