# Reusable MIOWS development prompts

Copy a prompt into your preferred coding assistant with AGENTS.md and llms.txt (or llms-full.txt). Attach the relevant current source when modifying existing code. Replace bracketed fields. Use synthetic data; do not attach real medical or customer information.

## 1. Generate a complete SSR application

```text
Build a small native MIOWS application for [purpose].
Use the checked-out MIOWS APIs; read AGENTS.md and docs/API.md first.
Use a trusted REG^APP hook and HANDLER(DEV,CONF,REQ,CTX).
Keep M business logic separate from MIOTPL templates and static assets.
Provide a route table, context contract, complete .m routines, HTML/CSS,
startup instructions and silent-on-success native tests.
Use bounded inputs and outputs. Reject callable-looking user context values.
Use escaped Mustache, mobile-friendly HTML, no frontend build tools.
Do not edit core routines, invent APIs or add production dependencies.
Report assumptions, security limitations and actual verification results.
```

## 2. Design a frontend from a context contract

```text
Generate responsive HTML/CSS for this MIOTPL context: [shape].
Use ordinary Mustache interpolation, sections, inverted sections and partials.
No invented helpers or data fields, raw untrusted HTML, inline event handlers
or script-context interpolation. Include labels, keyboard focus and empty states.
Return each template filename, its full contents, expected context fields
and synthetic examples. Do not change backend routes or add a build system.
```

## 3. Add a global-backed API

```text
Using examples/rest as a reference, add [resource] CRUD routes.
Document methods, paths, statuses, media types and authorization.
Use M globals in a dedicated application namespace, validate IDs and
request sizes, lock writes and keep error responses generic.
Use exact APIs from docs/API.md; inspect actual decoder signatures.
Specify whether input is form encoded or JSON; never assume auto decoding.
Provide negative tests for malformed data, missing records, unauthorized
requests, and size limits. Never disable default auth to make tests pass.
```

## 4. Add WebSocket interaction

```text
Use examples/realtime and MIOWS.m to implement [interaction].
Register WS^MIO during the application hook; document message contract,
authentication, origin policy and bounded frame/message sizes.
Use SENDTEXT^MIOWS for text; never emit HTTP after upgrade.
Keep byte operations distinct from text. Test ping/pong, UTF-8, partial
TCP delivery, disconnect and invalid input. Do not claim broadcast or
reconnect support unless implemented and tested.
```

## 5. Debug a regression

```text
Investigate this exact failure at commit [sha]: [sanitized output].
Inspect existing routines and assertions before editing.
Explain the causal path and distinguish hypotheses from verified facts.
Make the smallest compatible fix and add a regression test.
Preserve all prior assertions, silent-on-success native testing,
MAXSTRING safety and UTF-8 mode. Verify literal $$ extrinsics and
M command spacing. Run the affected gate and the full suite when possible.
If execution is unavailable, state it plainly; do not claim success.
```

## 6. Review a proposed change

```text
Review this diff against AGENTS.md and docs/API.md.
Flag invented APIs, unsafe indirection, template lambda injection,
missing authorization/CSRF, unbounded buffers, binary/text confusion,
missing NEW, stale $TEST, breaking changes and weakened tests.
Check example paths, startup order and actual verification evidence.
Prioritize actionable findings with routine/label references.
Do not rewrite unrelated code or imply production certification.
```

These prompts are starting points for development, not guarantees of correct generated code. See [LLM guide](LLM-GUIDE.md).
