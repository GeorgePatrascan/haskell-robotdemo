# haskell-robotdemo

A Haskell project demonstrating functional programming patterns through a robot navigating a grid. Uses the **Reader**, **Writer**, and **State** monads from `mtl` to model environment access, logging, and stateful command execution.

This is the Haskell reference implementation for the conference talk *"The Robot Who Knew Too Much"*. For the Java 21 port that mirrors these patterns using only the standard library, see [java-robotdemo](https://github.com/GeorgePatrascan/java-robotdemo).

## What it demonstrates

- **Pure movement** — `move :: Robot -> Robot` advances the robot one step in its current direction.
- **Writer monad** — `moveAndRecord` logs each movement alongside the computation.
- **Reader monad** — `safeMove` injects the grid as an environment and returns `Maybe Robot`.
- **State monad** — `execute` threads robot state through a sequence of `TurnLeft`, `TurnRight`, and `Move` commands.

## Project structure

```
src/Robot.hs       Core data types and functions
app/Main.hs        Example usage
test/RobotSpec.hs  Hspec test suite
test/Spec.hs       Test runner
```

## Prerequisites

- [Stack](https://docs.haskellstack.org/en/stable/README/)

## Build and run

```bash
stack build
stack run
```

## Tests

```bash
stack test
```

## License

BSD-3-Clause. See [LICENSE](LICENSE).
