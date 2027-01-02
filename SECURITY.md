# Security

## Report a problem

Please do not open a public issue. Use [Report a vulnerability](https://github.com/trimdev/overwatch/security/advisories/new) instead, which only the maintainer can read. Say what happens, how to repeat it, and which version of macOS and Blood you use.

Fixes go to `main`. There are no older versions to maintain.

## What Overwatch can reach

- It runs as you, without root and without a helper.
- It opens no port. It uses the network only if you set a `host`, and then only by starting `/usr/bin/ssh` with your own keys and settings. `BatchMode` is on, so it never asks for a password.
- What the other Mac sends is checked before it is shown. A sample that is too long or malformed ends the connection.
- It stores only its settings: the side of the Dock, the position of the floating strip, and the `host`. It starts at login only if you choose that in the menu.
- It calls macOS directly for the sensors, the window and the drawing. [`package.blood`](package.blood) lists the calls it may make, by name or by prefix, and the build refuses any other. There is no `std.Unsafe` code and there are no dependencies.
