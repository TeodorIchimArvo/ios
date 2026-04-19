---
name: migrate
description: Plans incremental Clean Architecture migration for a module. Maps current MVVM + Service Layer state to target layers with coexistence strategy. Does not implement — presents plan for review.
argument-hint: <module>
disable-model-invocation: true
---

Plan a Clean Architecture migration for: $ARGUMENTS

Provide guidance only — do not implement unless explicitly asked.

## Steps

### 1. Analyze current state
- Read the current implementation
- Map its architecture (likely MVVM + Service Layer + Manager)
- List all dependencies (what it depends on + what depends on it)

### 2. Define target state

```
Domain Layer (no framework dependencies)
├── Entities, Value Objects
├── Repository Protocols
└── Use Cases

Application Layer
├── Use Case Implementations
└── DTOs

Interface Adapters
├── ViewModels, Mappers
└── Presenters

Infrastructure (frameworks, SDKs)
├── Repository Implementations
└── Network Services (Supabase)
```

### 3. Plan migration

Principles:
- **Incremental** — never big-bang rewrite
- **Backward compatible** — existing code keeps working
- **Test-driven** — write tests for new layer before migrating
- **Dependency inversion** — domain defines protocols, infrastructure implements
- **Constructor injection** — replace `.shared` singletons with injected protocols

For each step: what changes, what test proves it works, what can be deleted after, risk level.

### 4. File organization

```
Arvo/Arvo/{Feature}/
├── Domain/
│   ├── Entities/
│   ├── ValueObjects/
│   ├── Repositories/  (protocols only)
│   └── UseCases/
├── Application/
│   └── UseCases/  (implementations)
├── Presentation/
│   ├── Views/
│   └── ViewModels/
└── Infrastructure/
    └── Repositories/  (implementations)
```

### 5. Coexistence rules
- New code: constructor injection
- Old code: continues using `.shared`
- Bridge layer adapts old singletons to new protocols
- No breaking changes to uninvolved features

## Output
1. Current state diagram
2. Target state diagram
3. Ordered migration steps with risk levels
4. Files to create, modify, delete
5. Test plan per step
6. Recommendation: migrate now or defer?
