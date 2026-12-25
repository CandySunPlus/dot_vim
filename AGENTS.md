## Architecture & Design

Apply every rule below when designing, planning, or changing features, modules, or APIs:

- **First principles**: Derive the design from the core problem, its invariants, and the minimal data flow before reaching for any pattern or precedent.
- **Earn every abstraction**: Solve today's requirement for concrete callers. Add a layer, interface, or option only when multiple real call sites share it or a real boundary (I/O, package, or trust) requires isolation.
- **Clear, direct architecture**: Give each responsibility one owner and each shared contract one source of truth. Favor shallow call stacks and deep modules with narrow interfaces so execution reads straight through.
- **Subtract to simplify**: Reshape or delete obsolete paths when requirements shift; retain backward compatibility only for an explicit external contract.
- **Deletion test**: Before finishing, audit every new file, layer, branch, and option — keep only what breaks a concrete requirement if removed.
