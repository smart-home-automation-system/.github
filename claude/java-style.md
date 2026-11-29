# Java written by Claude — the owner's style rules

How Claude writes Java in the services and libraries of this project, kept in git so that it survives a new system or
another machine. Imported into every session beside `working-rules.md`; a rule of the code style the owner gives goes
here, not into memory alone. The conventions of the whole project (tests, scheduling, properties) stay in
`organization.md`.

## Structure

- Controller -> service -> repository: a controller never injects a repository.
- Classes are imported, never fully qualified inline - in tests too.

## Reactive chains

- A branch on the value of a `Mono` is a chain (`filter`, `switchIfEmpty`), not an `if` or a ternary; pure helpers
  without a publisher may keep their `if`.
- **No chain nested inside an operator** (owner, 2026-11-29): the lambda of a `flatMap`, `concatMap`, `flatMapMany`,
  `switchIfEmpty`, `filterWhen`, `then` and the like holds one call - a named method - never a chain of operators of its
  own (`Flux.fromIterable(...).flatMap(...).then()` inside a `flatMap`). Each method reads as one level of operators; the
  inner chain gets a private method named after what it does. Not like this:

  ```java
  .flatMap(shedding -> Flux.fromIterable(properties.plugs())
      .flatMap(plug -> handle(plug, shedding.active()))
      .then(Mono.fromRunnable(() -> decided(shedding))))
  ```

  but `.flatMap(this::handleAll)` with the inner chain in `handleAll(Shedding)`. A single operator on a value
  (`Mono.just(x).map(...)` as the whole body is still one call) and the lambda of `map` / `filter` on plain values are
  fine.
