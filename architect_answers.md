# Phase 3 Architectural Test Answers

## Q1: Which SOLID principles did you apply to decouple the event dispatching from logging formats?

The codebase applies several SOLID principles to separate event dispatching from the different logging and output formats.

### Single Responsibility Principle (SRP)

Each class has one clear responsibility:

- `Event` represents the activity data, such as type, description, duration, and timestamp.
- `EventRouter` is responsible only for dispatching events to registered handlers.
- `ConsoleHandler` is responsible only for printing events to the terminal.
- `FileHandler` is responsible only for writing events to `lifetrack.log`.
- `SQLiteHandler` is responsible only for storing events in the SQLite database.
- `HtmlDashboardHandler` is responsible only for rewriting `dashboard.html` with the tracked activity dashboard.

This keeps formatting, persistence, and routing logic separated. The router does not know how console logging, file logging, database persistence, or HTML rendering works.

### Open/Closed Principle (OCP)

The system is open for extension but closed for modification. New behavior can be added by creating another handler class that implements `handle(event)` and registering it with the router.

For example, `HtmlDashboardHandler` was added without changing the internal logic of `EventRouter`. The router already supports any object that follows the handler interface, so new outputs such as dashboards, cloud logs, notifications, or analytics streams can be added through new handler classes.

### Dependency Inversion Principle (DIP)

`EventRouter` depends on the handler abstraction instead of depending on concrete logging classes. In this codebase, the abstraction is the shared `Handler` interface, which defines the expected `handle(event)` method.

Because the router only calls `handler.handle(event)`, it does not depend directly on `ConsoleHandler`, `FileHandler`, `SQLiteHandler`, or `HtmlDashboardHandler`. The high-level event dispatching policy is therefore independent from low-level output details.

Together, SRP, OCP, and DIP decouple the event dispatching flow from the logging formats and make the system easier to extend, test, and maintain.

## Q2: If you want to add a third custom handler, such as streaming to a dashboard or cloud log, do you need to modify the EventRouter class? Why or why not?

No, `EventRouter` does not need to be modified.

`EventRouter` stores registered handlers in an internal array and dispatches each event by calling `handle(event)` on every registered handler:

```ruby
@handlers.each { |handler| handler.handle(event) }
```

This means the router is not tied to any specific handler implementation. To add another custom handler, we only need to:

1. Create a new class that implements `handle(event)`.
2. Register an instance of that class with `router.register(...)`.

For example, a future `CloudLogHandler` or `StreamingDashboardHandler` could be added without changing `EventRouter`. This is an application of the Open/Closed Principle because the system can gain new output behavior through extension rather than by editing the router's dispatching code.

## Q3: What design pattern did you use to implement the router?

The router uses the Observer Design Pattern.

In this design:

- `EventRouter` acts as the subject, publisher, or event dispatcher.
- Handler classes act as observers or subscribers.
- `router.register(handler)` subscribes a handler to future events.
- `router.dispatch(event)` notifies every registered handler by calling `handle(event)`.

When a new `Event` is created in `lifetrack.rb`, the router broadcasts it to all registered observers. Each observer reacts in its own way: printing to the console, writing to a file, saving to SQLite, or generating the HTML dashboard.

This pattern is appropriate because one event can trigger multiple independent side effects without the event creator needing to know about every output destination. It keeps the application flexible, decoupled, and ready for additional handlers.
