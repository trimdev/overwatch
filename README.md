![Overwatch: your Mac's vital signs in a strip beside the Dock](docs/banner.png)

Overwatch is a macOS system monitor that stays in view next to the Dock. Each vital is a glass vessel that fills with the last two minutes of blood: dark means calm, bright red means busy or an alarm.

It is written entirely in [Blood](https://github.com/anomalyco/blood), without a line of C, Objective-C or Swift and without dependencies.

![The strip](docs/strip.png)

| Footprint | |
|---|---|
| Program size | 174 KB, plus the icon |
| Memory | 10 MB |
| CPU | about 0.4% of one core, with a sample every 2 seconds |
| While covered or asleep | no sampling and no drawing |

Measured on an M4 Mac mini with macOS 26.

## What it shows

| Vessel | Reading |
|---|---|
| **CPU** | Total load, split into user and system |
| **GPU** | Load and memory in use |
| **Memory** | Memory in use and swap. Turns red when macOS reports memory pressure |
| **Cores** | One vial for each core |
| **Battery** | Charge, on a MacBook |
| **Temperature** | Average of the performance cores, the GPU, and the fan speed |
| **Power** | What the whole Mac draws |
| **Network** | Traffic down and up |
| **Disk** | Reads and writes |
| **Free space** | What is left on the startup disk |
| **Load** | Load average, number of tasks, and uptime |
| **Top process** | The busiest of your processes |

## Build and run

You need an Apple silicon Mac with macOS 15 or later, [Blood](https://github.com/anomalyco/blood/releases) (tested with 0.0.25 and 0.0.30), and Apple's command line tools (`xcode-select --install`).

```sh
git clone https://github.com/trimdev/overwatch.git
cd overwatch
./build.sh && open build/Overwatch.app
```

`build.sh` signs the app for your own Mac. There is no notarized download yet.

## Use

Right-click the strip to:

- put it left or right of the Dock
- let it float, and drag it anywhere
- start it at login (move the app to Applications first)
- quit

The strip follows the Dock when the Dock's size or the display changes. If only a few vessels fit, the first ones stay. If neither side has room for one, the strip sits above the Dock, and the blue one above that.

### Watch a second Mac

Overwatch can show another Mac as well, in blue, on the other side of the Dock. It needs a Mac that you can reach with `ssh` and a key, without typing a password. Copy the app there and name the host as you do for `ssh`:

```sh
COPYFILE_DISABLE=1 tar --exclude '._*' -C build -cf - Overwatch.app | ssh mini 'mkdir -p Applications && tar -xf - -C Applications'
defaults write local.overwatch host mini
```

Then start Overwatch again and allow it to find devices on your local network. It asks the other Mac for a sample over `ssh` every 2 seconds, opens no port, and asks nothing while the blue strip is covered. If the other Mac goes away, the strip says "no answer" and tries again every 10 seconds. `defaults delete local.overwatch host` turns it off.

## Limits

- Without root, macOS shows the CPU time of your own processes only, so **Top process** never names a system process.
- The Dock's position comes from `CoreDockGetRect`, which Apple does not document, so a macOS update could break it.
- Intel Macs are not supported.

## How it works

| File | Job |
|---|---|
| `sense.blood` | Reads the sensors through Mach, sysctl, IOKit and the SMC. No root, no helper, no permission prompt |
| `link.blood` | Asks the other Mac for its samples over `ssh`, and answers when it is the other Mac |
| `look.blood` | Draws the vessels with Core Graphics and Core Text |
| `main.blood` | Owns the window, its place beside the Dock, and the menu |
| `overwatch_tests.blood` | The tests. Run them with `blood test` |

## License

[MIT](LICENSE)
