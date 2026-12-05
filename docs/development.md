# Development and simulation guide

Run commands from the repository root.

## Experiments

Choose **Repeated reflections**, **Matched line**, **Open end**, **Shorted end**,
**Capacitive charging**, **Inductive response**, **RLC ringing**, or **Sine standing wave**.
Press **Run**, pause at any time, or use **Single step** to advance one numerical step.
Playback speed is measured in line transits per wall-clock second; physical time
and transit time are shown below the plots.

The source defaults to an ideal voltage source (0 Ω source resistance) and supports
a step, a rectangular pulse, a single-cycle sine pulse, and continuous sine excitation. Source matching presets explicitly
set their source resistance. Terminations are
open, shorted, resistive, capacitive, inductive, or series RC/RL/RLC. Settings use
SI units, including seconds, farads, and henries; scientific notation is accepted.
Valid settings edits apply automatically and reset playback to paused. Incomplete
or invalid input leaves the current experiment intact and displays a validation message. **Reset** discards unapplied edits and restarts the active circuit.
Selecting a preset immediately installs it and pauses playback. Selecting a source
waveform applies the current settings and resets playback immediately; invalid
settings leave the active simulation unchanged. The active waveform is shown
beside the simulation time.

**Sine pulse** emits one full sine cycle over the selected **Pulse width**, then
returns to zero. Its frequency is the inverse of its width; the separate frequency
field applies only to continuous **Sine**. The sine pulse requires at least 100
simulation steps across its width.

The default pulse lasts 12.5 ns, a quarter of the default line transit time, so
both edges fit on the line before reflection. Longer pulse widths are allowed;
when the width exceeds the transit time, the leading edge reaches the load
before the source switches off, initially resembling a step.

The dark studio interface uses red voltage waves and green current waves.
Choose **Voltage** or **Current** in the toolbar to display one quantity at a time.
Changing the displayed quantity preserves playback and simulation time. Playback targets 240 frames
per second with display-only subcell interpolation, while the numerical solver
retains its fixed step. Time and step readouts use stable, fixed-width fields
and refresh at 10 Hz during playback; pausing or single-stepping updates them
immediately. The event loop services native input and scrolling while waiting
for the next wave update, including when simulation playback is paused. Actual
presentation rate depends on the display refresh rate and rendering workload.
A new wave document is prepared only after GTK has painted the previous one.

**Traveling components** separates the forward/backward waves. Positive current
points toward the load, so a backward voltage wave has negative current.
Set **Min** and **Max** in the **Y limits** row directly beneath the plots. Voltage
and current keep separate ranges, shared by both line panels. Limits persist across
amplitude edits, other circuit changes, Reset, presets, and plot selection. Editing
limits preserves simulation time and playback. Incomplete, nonfinite, or reversed
bounds leave the last valid range intact and show an error beside the inputs.
**Rescale** explicitly fits both quantities again and replaces any manual bounds;
its voltage range covers at least −2× to +2× the source amplitude.
A new circuit begins unenergized, with its source
boundary launched at time zero.

Resistance absorbs energy. Ideal reactive circuits can oscillate indefinitely;
a resonantly driven ideal circuit can grow without settling. Sine excitation has
a periodic steady response, not a constant DC voltage. The application does not
add artificial damping or automatically declare convergence.

## Two-port networks

**Network → 1-port** keeps the original source, line, and load experiment.
**Network → 2-port** inserts a network between two identical lines:
source → input line → port 1 [S] port 2 → output line → load.
Both lines share impedance, length, propagation speed, and cell count. Length and
cells are per line, so the complete path has twice the displayed line transit time.
Playback speed continues to count individual line transits per wall-clock second.

Edit the four text fields directly in the circuit’s two-port block. They are arranged
as the matrix [S11, S12; S21, S22]. Valid edits immediately reset and pause the
simulation; incomplete values remain visible without changing the active circuit.
The fields support keyboard focus and the same scientific notation as sidebar settings.

Enter S11 (input reflection), S21 (forward transmission), S12 (reverse transmission),
and S22 (output reflection) as signed real linear coefficients, not decibels.
Both reference impedances equal the common line impedance. The coefficients are
constant at all frequencies; there is no internal delay or stored network energy.
Complex phase, frequency-dependent data, and Touchstone import are not supported.
All existing source waveforms and load types work in both modes.

At each numerical step, incoming voltage waves a1 from the input line and a2 from
the output line produce outgoing waves simultaneously:

```text
b1 = S11*a1 + S12*a2    (toward the source)
b2 = S21*a1 + S22*a2    (toward the load)
```

**Two-port through** uses S11 = S22 = 0 and S21 = S12 = 1 with matched source and
load. **Two-port attenuator** changes both transmission coefficients to 0.5,
halving traveling voltage and reducing traveling power to a quarter.
The original presets select one-port mode. Switching modes preserves the last
valid coefficients; Reset discards invalid draft edits and restores the active mode.

Two-port plots show input and output lines in separate columns for the selected
quantity, with shared vertical scales. Distance starts at zero on each line. Positive
current always points toward the load, including the output line; current entering
port 2 therefore has the opposite sign. Traveling components and display interpolation
respect each line's endpoints, including the discontinuity across the network.

Finite gain values and nonreciprocal coefficients are allowed. Active networks can
supply energy and feedback can grow without settling. Numerical range checks stop
before committing an unsafe step, retain the last valid waveform, and show a message;
reduce excitation or gain and reset to continue. Energy includes both lines and the
reactive load, and need not be conserved by an active or dissipative network.

## Build and test

Supported release targets: Linux x86-64 and Apple Silicon macOS. Install a compatible
published Sun compiler first. Linux needs Git, Python, CMake, Ninja, Clang,
GObject introspection metadata, GStreamer development libraries, X11/Xext
development libraries, GTK4 development libraries, librsvg development libraries,
`pkg-config`, Xvfb, xauth, D-Bus, and DejaVu fonts. macOS needs Homebrew `gtk4`,
`librsvg`, `pkgconf`, `coreutils`, `cmake`, `ninja`, `python`,
`gobject-introspection`, and `gstreamer`.
`sun dep install` installs additional requirements declared by Git dependencies.

```sh
sun dep install --config sun-config.json --yes
./scripts/install-dependencies.sh
./build.sh --test                 # Sun-only physics and state tests
./build.sh --plot-test            # Plot and XML-view checks; no display
./build.sh --build
./build/sun_tline
```

Run all checks with an available desktop using `./build.sh --all`. On Linux:

```sh
xvfb-run -a dbus-run-session -- ./build.sh --all
sun fmt --check src tests
```

The dependency installer resolves the Git packages in `sun-config.json` and builds
`sun_ui`, `sun_plot`, `sun_viewc`, the GTK adapter, and `sun_gobject` with the application's
compiler. Sun manages source checkouts and generated bindings under `.sun/`.
Dependencies use SSH URLs and `main`; CI rewrites GitHub SSH URLs to HTTPS.
Set a dependency's `version` to a branch, tag, or commit to select another revision.
Use `sun build --refresh-sources` to refresh cached revisions explicitly.

Dependency resolution records and licenses live in `build/dependencies/`;
the compiler version is recorded in `build/sun-version.txt`. CI retains these
records with the packaged artifacts. `SUN_EXECUTABLE` selects the compiler for
both dependency setup and application builds.

`sun-config.json` declares the named products and their generation/build scripts.
`scripts/build_view.sh` supplies the GTK and drawing-host linker flags.
The `build.sh` wrapper queries `sun describe` for their actual output paths and
copies the GUI executable to `build/sun_tline` for packaging and manual use.
The application requires the drawing APIs from the selected `sun_ui` revision.
Legacy `SUN_UI_BUILD`, `SUN_GOBJECT_BUILD`, `SUN_UI_RELEASE`, and
`SUN_GOBJECT_RELEASE` overrides are no longer used.

## UI organization

`src/sun_tline.view.xml` composes the window from section components.
`src/components.view.xml` defines those sections and the reusable labeled field,
including conditional controls, stable keys, and state bindings.
`src/components.registry.xml` lists the component sources for `sun_viewc`.
`src/theme.view.xml` owns the shared palette and control styles. The window is an
XML component with a borrowed `app.State` parameter; the Sun wrapper installs its
theme and calls that component.
`src/view.sun` supplies display text and mounts the native drawing surfaces;
`src/controls.sun` defines semantic actions and handles events. Physics remains in
`model.sun`, application state in `state.sun`, and plot rendering in `plots.sun`.
`src/main.sun` owns GTK setup, playback, and shutdown. Native acceptance checks live
in `tests/native/acceptance.sun`, compiled into the application for `--self-test`.

Like `sun_video_editor`, the GUI build runs the dependency-provided `sun_viewc`
through `scripts/generate_view.sh`. It compiles the XML and included theme to
`$SUN_BUILD/generated/sun_tline.view.sun`, then compiles that source into the
application. Edit the XML sources, never the generated Sun. No XML files are
needed at runtime. XML errors fail the build before application compilation.

The current XML compiler does not support `Drawing` elements. The XML therefore
uses three named, empty columns (`waves`, `input-circuit`, `output-circuit`) as
slots. `controls.view` turns them into registered drawing elements before the view
reaches the renderer; sizing and placement stay in XML.

Keep sections in separate XML components instead of building one large generated
function: this significantly reduces optimizer work. To inspect build costs, run
`SUN_TIMINGS_DIR="$PWD/build/timings" ./build.sh --build` and read the generated JSON
stage reports. The compiler reuses unchanged outputs based on their input hashes.

`./build.sh --plot-test` also generates and tests the view without GTK. It checks
conditional settings, selector bindings, drawing slots, the compact S-parameter
matrix, and axis controls beneath the plots. `./build.sh --test` remains independent
of UI generation. Native acceptance tests exercise the compiled XML controls too.

## UI identities and events

Controls use descriptive keys scoped to their parent, such as `toolbar-part/toolbar/run` and
`circuit-part/circuit/network/matrix/s21`. XML components add stable parent scopes;
reusable sidebar fields have an `input` child within their field key. `sun_ui`
assigns the native integer identities and reuses them
across updates. Keep keys stable when labels, values, or surrounding controls change.

`controls.Action` names semantic actions independently of those keys. Numeric edits
share `Action.EditField` and carry an `app.Field` identifier in their event payload.
`app.Field`, the choice modules, and `app.Preset` centralize ordered storage and
selector indices; `controls.Drawing` names the registered drawing surfaces. Do not
encode field indices in action ranges or derive widget identity from insertion order.

## Packages

After a successful build and tests:

```sh
./scripts/package-linux.sh        # Linux Debian package, extraction and launch test
./scripts/package-macos.sh        # Relocated, ad-hoc-signed app and DMG on macOS
```

For local dependency overrides, also set `SUN_UI_SOURCE` and `SUN_GOBJECT_SOURCE`
to their repository roots so packaging can include license notices. Linux packaging
requires `dpkg-dev` and native library package metadata. Install the Debian package
with `sudo apt install ./build/sun-tline_amd64.deb` and launch **Sun Tline** from the
desktop menu. The macOS DMG contains an app to drag into Applications. It is ad-hoc
signed, not notarized; macOS may require approving it in Privacy & Security.

The Linux CI job uses `ghcr.io/namo-robotics/sun-dev:ubuntu26.04-llvm20` from
`sun_infra`. It supplies LLVM and the complete musl C/C++ toolchain needed to
build the static `sun_viewc` host tool. The job installs the published Sun compiler,
application libraries, and headless test tools on top. GHCR access uses the job
token with `packages: read`; the `sun-dev` package must grant this repository read
access if it is private. macOS uses the native Homebrew toolchain.

CI validates both platforms, builds packages, and updates the same private `dev
prerelease only when both platform jobs succeed. Each successful publication
replaces the package, checksum, and provenance assets and moves the `dev` tag
to the tested commit. Pushes to `main` and manual
runs of the **CI** workflow on `main` can publish a release. The DMG is mounted
and its app copied to a fresh path, then checked for signatures, library
relocation, and native GTK behavior with a clean environment before publication. No public package registry is used.

## Numerical model

The engine uses two fixed-size circular wave buffers per line with one cell transit per
step: `dt = length / (velocity * cells)`. Voltage is `V+ + V-`; current is
`(V+ - V-) / Z0`. All source, network, and load arrivals are evaluated before updating any
buffer. Source resistance reflects returning waves with `(Rs-Z0)/(Rs+Z0)`.

The load is driven by the arriving wave's equivalent voltage `2 V+` through `Z0`.
Resistors use their exact reflection relation. Capacitors and inductors use
trapezoidal companion equations with retained voltage/current state. This follows
wave-digital modeling principles described in Julius O. Smith's *Physical Audio
Signal Processing*, “Wave Digital Filters”.

The default is 512 cells; 32–16384 are supported. Reactive time scales and pulse
widths must span at least 20 steps, and sine periods at least 100. Double resolution
to check convergence. Abrupt step/pulse edges have the expected grid-time
quantization, and narrow spatial details can be lost in the display's reduced
sampling. Simulation work is bounded per event-loop turn. Delayed updates retain pending
physical time and catch up in batches without skipping numerical steps; sustained
overload can still make playback fall behind wall time. Long-running or overflowing experiments stop with a
message instead of displaying invalid values.

Tests also cover two-port arrival timing, simultaneous scattering, gain, all load
types against an equivalent uninterrupted line, energy, mode switching, and overflow.
Tests cover analytical resistive and reactive responses, RLC convergence, complex
sine impedance, undamped pulse energy, dissipative decay, input validation, bounded
history, and playback independence. Native tests exercise actual controls, every
preset, document replacement, resizing, and resource cleanup.

All simulation, UI, and test logic is Sun. XML, YAML, JSON, SVG, desktop metadata, and
small shell scripts provide configuration and packaging. There is no arbitrary
circuit editor, distributed line loss, Windows release, or Intel macOS release.
