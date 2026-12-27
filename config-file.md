# The config file

Everything the skimmer can be told on its command line can be put in one
JSON file instead. The file is a different spelling of the same options, not
a second set of settings: the skimmer turns the file back into the command
line it stands for and reads that, so every option, every default and every
check is exactly the command line's. Whatever `--help` says of an option is
true of its key here.

## Contents

- [Starting with a file](#starting-with-a-file)
- [Where the file lives](#where-the-file-lives)
- [A first file](#a-first-file)
- [The rules of the file](#the-rules-of-the-file)
- [The structure](#the-structure)
- [Every key](#every-key)
- [Examples](#examples)
- [Errors](#errors)
- [Making a file from a command line](#making-a-file-from-a-command-line)
- [Docker](#docker)
- [The Config tab](#the-config-tab)
- [Setting it up from the web page](#setting-it-up-from-the-web-page)
- [Versions of the file](#versions-of-the-file)

## Starting with a file

| You run | It does |
|---|---|
| `ubersdr-skimmer` (no arguments) | reads the file at the [default location](#where-the-file-lives). With no file there it has no source of IQ: it runs the web page alone, on port 9101 (`http://localhost:9101/`), with the [setup wizard](#setting-it-up-from-the-web-page), which writes the file and starts the skimmer from it. Ctrl-C (or SIGTERM) stops it |
| `ubersdr-skimmer --config PATH` | reads that file. A file that is missing or wrong is an error (exit 2), never a quiet fall back to the defaults |
| `ubersdr-skimmer --config PATH --anything` | an error: `--config takes no other options: put them in the file`. A file and options are never mixed, so what runs is always what one of them says |
| `ubersdr-skimmer --url ... (any options)` | the command line, as always. The default file is **not** read |
| `ubersdr-skimmer --help`, `--version`, `--hpsdr-discover`, `--hash-password` | as always: these are commands, not settings, and are never in a file |
| `ubersdr-skimmer --write-config [PATH] (options)` | checks the options and writes them as a file (default: the default location), then exits. See [Making a file from a command line](#making-a-file-from-a-command-line) |

## Where the file lives

Where each system keeps an application's settings: kept across restarts,
updates and reinstalls, and never in the cache (which `--clear-cache`
empties).

| System | Default file |
|---|---|
| Linux | `$XDG_CONFIG_HOME/ubersdr-skimmer/config.json`, else `~/.config/ubersdr-skimmer/config.json` |
| Windows | `%APPDATA%\ubersdr-skimmer\config.json` (`C:\Users\<you>\AppData\Roaming\ubersdr-skimmer\config.json`) |
| Docker image | `/data/config/ubersdr-skimmer/config.json`, a volume (see [Docker](#docker)) |

The downloaded lists, FFTW wisdom and RBN state stay where they are
(`~/.cache/ubersdr-skimmer`, `%LOCALAPPDATA%\ubersdr-skimmer`). With neither
`$HOME` nor `$XDG_CONFIG_HOME` (Linux), or no `%APPDATA%` (a Windows service
account), there is no default file: `--config PATH` still works. The Config
tab shows the default path whichever way the skimmer was started.

The file holds passwords (the receiver's, QRZ.com's, the Radio tab's): the
skimmer warns at start when others can read it (Linux: any group or other
permission bit; `chmod 600` it).

## A first file

The skimmer on an UberSDR receiver, skimming four bands, reporting to RBN:

```json
{
  "version": 1,
  "station": { "call": "MM9PSY", "locator": "IO86ha" },
  "source": {
    "ubersdr": { "url": "http://ubersdr:8080", "mode": "iq192", "bands": ["80", "40", "30", "20"] }
  },
  "reporting": { "rbn": { "enabled": true } }
}
```

That is this command line, word for word:

```
ubersdr-skimmer --call MM9PSY --locator IO86ha --url http://ubersdr:8080 --mode iq192 --bands 80,40,30,20 --rbn
```

Everything not in the file is the option's default, as when it is left off
the command line.

## The rules of the file

1. **JSON, UTF-8.** One object. JSON has no comments: any key starting with
   `_` is ignored wherever it is (`"_comment": "why 40 m is off"`).
2. **`version` is required**, and is `1` (see [Versions](#versions-of-the-file)).
3. **Every other key must be known.** A key the skimmer does not know is an
   error, never ignored: a mistyped key must not silently drop a setting.
4. **A key left out, or `null`, is the default**, as an option left off the
   command line. `null` lets a file list every key (as `--write-config
   --all` writes it) without changing anything.
5. **Types are JSON's own.** A switch is `true`/`false`, a number a number, a
   text a string. A number given as a string (`"7300"`) is an error, not
   converted.
6. **Switches say what is on.** The command line's `--no-...` options are the
   same keys set `false`: `--no-rtty` is `"rtty": { "enabled": false }`,
   `--no-gap-fill` is `"gap_fill": false`.
7. **Band lists** are an array of the names `--bands` takes (`["40", "20"]`,
   with stream centres in kHz as strings, `"14100"`), or one of the words
   the option takes as a string: `"all"`, `"none"`, `"skimmed"` (`--ft8`,
   `--js8`, `--wspr` given with no list: the skimmer's own bands).
8. **Paths** are as the program sees them: relative ones from where it was
   started, as on the command line. On Windows, write `\\` or `/`.
9. **The structure says where a setting applies.** A radio's own settings sit
   in its object; a setting for every radio in `radio_defaults`. On the
   command line the same thing is said by where an option stands (before any
   `--hpsdr`, or after one), which is easy to get wrong; in the file it
   cannot be.
10. **Checks are the command line's.** Ranges, combinations ("give one
    source", "--rbn needs live input", "no band on two radios") are checked
    by the same code, and the error names the file's key (see [Errors](#errors)).

## The structure

```jsonc
{
  "version": 1,
  "station":        { ... },   // who: call, name, QTH, locator
  "source":         { ... },   // exactly one of: "ubersdr", "input", "radios"
  "radio_defaults": { ... },   // with "radios": what every radio takes unless it says otherwise
  "capture":        { ... },   // recording the IQ, stopping after a time
  "streams":        { ... },   // how streams are placed
  "cw":             { ... },   // CW skimming and its decoder
  "spots":          { ... },   // which spots go out, and how often
  "rtty":           { ... },
  "jtty":           { ... },
  "psk":            { "psk31": { ... }, "psk63": { ... }, "psk125": { ... }, "qpsk31": { ... } },   // each on unless its bands are "none"
  "digital":        { ... },   // the FT8, FT4, FT2 and JS8 dial table
  "ft":             { "ft8": { ... }, "ft4": { ... }, "ft2": { ... } },
  "js8":            { ... },
  "wspr":           { ... },   // WSPR and FST4W
  "programs":       { ... },   // the WSJT-X programs, when they decode instead
  "reporting":      { "rbn": { ... }, "pskreporter": { ... }, "spot_stream": { ... }, "wsprnet": { ... }, "wsjtx_out": { ... } },
  "qrz":            { ... },
  "telnet":         { ... },
  "web":            { ... },
  "admin":          { ... },   // the web page's admin: its password, who may
  "output":         { ... },   // stdout: JSON, tracks
  "data":           { ... }    // cty.dat, MASTER.SCP and the other lists
}
```

Sections a run does not need are left out. Only `version` and `source` are
needed for a live run (and `source` only because a live run needs one).

### The source

`source` says where the IQ comes from: one of these, or `ubersdr` and
`radios` together (radios beside the receiver).

- `"ubersdr"`: an UberSDR receiver (`--url`).
- `"input"`: a file of raw IQ (`--input`), offline.
- `"radios"`: an array of radios, each one an HPSDR radio, a ka9q-radio
  radiod, a KiwiSDR running kiwi-offload, a Hermes Lite 2 on the
  kiwi-offload gateware, an SDRplay RSP, an Airspy HF+, an Airspy R2 or Mini, an RTL-SDR, an RX888 MkII,
  a Microtelecom Perseus, or (Windows) a radio through its
  Skimmer Server driver. Each is an
  object with `"kind"` saying which, and only the keys that kind takes.
  Radios of different kinds may be given together (a KiwiSDR for 80 m
  beside a radiod for 40 m), as on the command line: each with bands of its
  own, no band on two radios.
- `"ubersdr"` and `"radios"` together: the receiver with radios beside it,
  each with bands of its own (no band on two of them). The receiver's keys
  are its own; `radio_defaults` are the radios' alone, and a radio's own
  keys are its own (it takes none of the receiver's: its calibration, its
  mode). A recording (`input`) stands alone.

## Every key

Each table gives the key, its type, the option it stands for, and what it
does in a few words. `--help` has the whole of each. Types: **bool**,
**int**, **number**, **string**, **bands** (rule 7), **enum** (one of the
words listed), **path** (a string, rule 8).

### `version`

| Key | Type | Option | |
|---|---|---|---|
| `version` | int | none | the file's version: `1` |

### `station`

| Key | Type | Option | |
|---|---|---|---|
| `call` | string | `--call` | your callsign; spots go out as CALL-# (default: the receiver's skimmer call) |
| `name` | string | `--name` | the operator, for the telnet sign-on and RBN |
| `qth` | string | `--qth` | the location |
| `locator` | string | `--locator` | 6-character locator |

### `source.ubersdr`

| Key | Type | Option | |
|---|---|---|---|
| `url` | string | `--url` | the receiver, `http://host:8080` (required) |
| `password` | string | `--password` | its password, if it has one |
| `mode` | enum `iq48` `iq96` `iq192` `iq384` | `--mode` | the IQ streams' width (default iq96) |
| `margin_db` | int | `--margin` | reduced-depth IQ, 10-60 dB under the noise; 0 lossless (default 15) |
| `insecure` | bool | `--insecure` | do not check its TLS certificate |
| `gap_fill` | bool | `--no-gap-fill` when `false` | silence where its packets went missing (default true) |
| `bands` | bands | `--bands` | the bands skimmed, `"all"` or a list; `"10:cw"`, `"10:beacons"`, `"6:cw"`, `"6:beacons"` one segment of 10 or 6 m alone (`["all", "10:cw"]`: every band, 10 m's CW segment only). `"4"`, `"2"`, `"70cm"` (never in `"all"`) on a radio that reaches them, each on a radio of its own |
| `freq_hz` | number | `--freq` | one stream at this centre instead of `bands` |
| `six_metres` | enum `cw` `whole` `off` | `--six-metres` | 6 m in `bands` (default whole) |
| `freq_calibration` | number or string | `--freq-calibration` | how far the radio reads high, every frequency divided by it (as Skimmer Server's `FreqCalibration`): `1.000000468` or `"+0.5ppm"` |
| `freq_calibration_since` | string | `--freq-calibration-since` | when it was put in use, UTC `"2026-10-26T00:20:31Z"`: written with it when the calibration changes while running |
| `auto_calibrate` | bool | `--auto-calibrate` | with RBN, calibrate by SM7IUN's daily skew as each list comes in |
| `radio_tab` | bool | `--no-radio` when `false` | a Radio tab on its own session (default true) |
| `radio_password` | string | `--radio-password` | only a page that gives this tunes the Radio tab |

### `source.input`

| Key | Type | Option | |
|---|---|---|---|
| `file` | path | `--input` | raw interleaved IQ; `"-"` for stdin (required) |
| `format` | enum `cf32` `cs16` | `--format` | (default cf32) |
| `rate_hz` | number | `--rate` | its sample rate (required) |
| `freq_hz` | number | `--freq` | its centre frequency (required) |
| `freq_calibration` | number or string | `--freq-calibration` | every frequency divided by this, as a receiver's |
| `freq_calibration_since` | string | `--freq-calibration-since` | when it was put in use (UTC) |

### `source.radios[]`

Every radio, of any kind:

| Key | Type | Option | |
|---|---|---|---|
| `kind` | enum `hpsdr` `ka9q` `kiwi` `hl2` `sdrplay` `airspyhf` `airspy` `rtlsdr` `rx888` `perseus` `driver` | `--hpsdr`, `--ka9q`, `--kiwi`, `--hl2`, `--sdrplay`, `--airspyhf`, `--airspy`, `--rtlsdr`, `--rx888`, `--perseus`, `--driver` | which kind of radio (required) |
| `bands` | bands | `--bands` after the radio | its bands (no band on two radios); `"10:cw"` and the like one segment alone, as the receiver's |
| `freq_hz` | number | `--freq` after the radio | one receiver at this centre instead |
| `mode` | enum `iq48` `iq96` `iq192` `iq384` | `--mode` after the radio | its receivers' width (a driver: no iq384; a Kiwi, an HL2 or an RSP: only a `freq_hz` stream's) |
| `freq_calibration` | number or string | `--freq-calibration` after the radio | its own calibration |
| `freq_calibration_since` | string | `--freq-calibration-since` after the radio | when it was put in use (UTC): written with it when it changes while running |
| `auto_calibrate` | bool | `--auto-calibrate` after the radio | with RBN, this radio's calibration by SM7IUN's daily skew (any number of radios; `radio_defaults`' for every radio) |
| `six_metres` | enum `cw` `whole` `off` | `--six-metres` after the radio | its own 6 m |

`kind: "hpsdr"` adds:

| Key | Type | Option | |
|---|---|---|---|
| `address` | string | `--hpsdr` | its IP, name or MAC (required) |
| `protocol` | int 1 or 2 | `--hpsdr-protocol` | (default: as it answers) |
| `attenuator_db` | int 0-31 | `--hpsdr-att` | its step attenuator (default: HermesIntf's AGC) |
| `low_streams` | bool | `--low-streams` | streams placed as an UberSDR's, 2 kHz below each band |
| `radio_tab` | bool | `--no-radio` when `false` | a Radio tab on its spare receiver (default true) |
| `radio_password` | string | `--radio-password` | its own Radio tab password |
| `cwsl` | bool | `--cwsl` | Windows: share its IQ in CWSL memories |
| `cwsl_blocks` | int 0-1024 | `--cwsl-blocks` | Windows: its own CWSL memory size |
| `cwsl_suffix` | string | `--cwsl-suffix` | Windows: its CWSL names' suffix |

`kind: "ka9q"` adds:

| Key | Type | Option | |
|---|---|---|---|
| `status` | string | `--ka9q` | radiod's status group, `hf-status.local` (required) |
| `iface` | string | `--ka9q-iface` | the interface it is reached on |
| `data` | string | `--ka9q-data` | the channels' data group |
| `encoding` | enum `f32` `s16` | `--ka9q-encoding` | (default f32) |
| `agc.on` | bool | `--ka9q-agc on\|off` | radiod's AGC on each channel (default true) |
| `agc.gain_db` | number -100-100 | `--ka9q-gain` | a fixed gain instead; needs `agc.on` false or left out |
| `agc.hang_s` | number 0-60 | `--ka9q-agc-hang` | |
| `agc.recovery_db_s` | number 0-1000 | `--ka9q-agc-recovery` | |
| `agc.headroom_db` | number 0-100 | `--ka9q-headroom` | |
| `agc.threshold_db` | number 0-100 | `--ka9q-agc-threshold` | |
| `radio_tab` | bool | `--no-radio` when `false` | a Radio tab on a channel of its own |
| `radio_password` | string | `--radio-password` | |

`kind: "kiwi"` adds (the KiwiSDR, or FlyDog SDR, must be running
[kiwi-offload](https://github.com/madpsy/kiwi-offload/), which replaces its
stock firmware and software; a stock KiwiSDR cannot be used):

| Key | Type | Option | |
|---|---|---|---|
| `host` | string | `--kiwi` | its kbridge's address, `kiwisdr.local` or `HOST:PORT` (port 9073) (required) |
| `bits` | int 8, 10, 12 or 14 | `--kiwi-bits` | bits per sample on its links (default 12); checked to fit at the start |
| `width` | enum `band` `skimmed` | `--kiwi-width` | each slice the whole band (default), or only what is decoded there |
| `region` | enum `auto` `1` `2` `3` | `--kiwi-region` | the IARU region whose band edges the slices take (default: by `station.locator`) |
| `data` | enum `udp` `tcp` | `--kiwi-data` | how the stream comes: over UDP (default), or on the TCP connection (a tunnel, a network without UDP) |
| `radio_tab` | bool | `--no-radio` when `false` | a Radio tab on a slice of its own |
| `radio_password` | string | `--radio-password` | |

`kind: "hl2"` adds (the Hermes Lite 2 must be running hermeslite2's
kiwi-offload gateware, `hl2b5up_ko.rbf`, with its 15 receivers; on the stock
gateware it is an `hpsdr` radio). Each band is one receiver, as wide as what
is skimmed there, at 16 bits:

| Key | Type | Option | |
|---|---|---|---|
| `host` | string | `--hl2` | its IP, or `IP:PORT` (port 1024) (required) |
| `lna_db` | int -12-48 | `--hl2-lna` | a fixed LNA gain (default: its AGC) |
| `reference.in` | enum `crystal` `10m` `76.8m` | `--hl2-ref-in` | its ADC clock's reference: the crystal (default), 10 MHz on CL1, or another HL2's 76.8 MHz on CL1 |
| `reference.out` | enum `off` `10m` `76.8m` | `--hl2-ref-out` | its CL2 output (default off) |
| `reference.keep` | bool | `--hl2-ref-keep` | its clock chip left as it is at exit (default: back to the crystal) |
| `filter` | string | `--hl2-filter` | an N2ADR filter board's relays: `auto` (default: chosen from the bands skimmed), `none`, `hpf`, `lpf160` ... `lpf10`, a band (`160m` ... `10m`) or 0-0x7f, joined by `+` (see the README) |
| `radio_tab` | bool | `--no-radio` when `false` | a Radio tab on a receiver of its own |
| `radio_password` | string | `--radio-password` | |

`kind: "sdrplay"` adds (the SDRplay API must be installed: SDRplay's own,
3.15 or later, or OpenRSP's; the Docker image has OpenRSP's). The RSP takes
in one window, 1.4 MHz wide for one band, 4.8 MHz (14 bits) or 6.5 MHz (12
bits) for several, and each band is cut out of it as a stream of its own.
Bands that no one window holds are refused at the start, saying the groups
that do (160+80+60 m, 30+20 m, 17+15 m, ...). An RSPduo's two tuners are two
radios, `"SERIAL:1"` and `"SERIAL:2"`, each with bands of its own (one band
each, as its dual-tuner mode has 1.4 MHz a tuner):

| Key | Type | Option | |
|---|---|---|---|
| `rsp` | string | `--sdrplay` | its serial number, or `any` (the only one there is); an RSPduo's tuner as `SERIAL:1` or `SERIAL:2` (required) |
| `antenna` | enum `A` `B` `C` `hiz` | `--sdrplay-antenna` | its input (default A): an RSP2's A, B or Hi-Z; an RSPduo's tuner 1 A or Hi-Z; an RSPdx's A, B or C |
| `gain` | string | `--sdrplay-gain` | `agc` (default), `agc:LNA` (the AGC, the LNA no lower than that state), or `GR:LNA` fixed (IF gain reduction 20-59 dB, LNA state) |
| `notches` | bool | `--no-sdrplay-notches` when `false` | its FM broadcast and DAB notch filters, where it has them (default true) |
| `radio_tab` | bool | `--no-radio` when `false` | a Radio tab on a stream of its own, anywhere in its window |
| `radio_password` | string | `--radio-password` | |

`kind: "airspyhf"` adds (its library is built in: nothing to install). An
HF+ sends one stream, up to 1180 kHz wide on firmware R6 (730 kHz on older
firmware): one band, cut out of it as a stream of its own; to 31 MHz, or
4 m or 2 m on its VHF input, but never 6 m or 70 cm. More bands than one stream holds are refused at the start:

| Key | Type | Option | |
|---|---|---|---|
| `serial` | string | `--airspyhf` | its serial number, 16 hex digits, or `any` (the only one there is) (required) |
| `gain` | string | `--airspyhf-gain` | `agc` (default), `agc:low` (its AGC at its low threshold), or `ATT` fixed (its attenuator, 0-48 dB in 6 dB steps, AGC off); each `+preamp` or not, e.g. `12+preamp` |
| `radio_tab` | bool | `--no-radio` when `false` | a Radio tab on a stream of its own, anywhere in its stream |
| `radio_password` | string | `--radio-password` | |

`kind: "airspy"` adds (an Airspy R2 or Mini; its library is built in; on
Windows it needs WinUSB, `--airspy-driver install`). It tunes from 24 MHz up:
one band of 12 m, 10 m, 6 m, 4 m, 2 m and 70 cm, cut out of its stream as a
stream of its own. More bands than that are refused at the start. Not tried
on a real one yet:

| Key | Type | Option | |
|---|---|---|---|
| `serial` | string | `--airspy` | its serial number, 16 hex digits, or `any` (the only one there is) (required) |
| `gain` | string | `--airspy-gain` | `agc` (default: the skimmer's AGC), or one of its 22 gain steps fixed, `"0"` to `"21"`; each `+linearity` or `+sensitivity` (which stages the gain is taken in) or neither (linearity to 6 m, sensitivity above), e.g. `agc+linearity` |
| `bias_tee` | bool | `--airspy-bias-tee` | 4.5 V on its antenna input, for an active antenna (default false) |
| `radio_tab` | bool | `--no-radio` when `false` | a Radio tab on a stream of its own, anywhere in its stream |
| `radio_password` | string | `--radio-password` | |

`kind: "rtlsdr"` adds (its driver is built in; on Windows it needs WinUSB,
`--rtlsdr-driver install`). A dongle sends one 2.4 MS/s stream, 1.92 MHz of
it used: one band, cut out of it as a stream of its own. HF needs an
RTL-SDR Blog V4 (a V3 reaches it by direct sampling); 6 m, 4 m, 2 m and 70 cm any dongle. More
bands than one stream holds are refused at the start:

| Key | Type | Option | |
|---|---|---|---|
| `serial` | string | `--rtlsdr` | its serial number, as `--rtlsdr-check` lists it, or `any` (the only one there is) (required) |
| `gain` | string | `--rtlsdr-gain` | `agc` (default: the skimmer's AGC), or the tuner's gain fixed, `"0"` to `"50"` dB |
| `bias_tee` | bool | `--rtlsdr-bias-tee` | 4.5 V on its antenna input, for an active antenna (default false) |
| `radio_tab` | bool | `--no-radio` when `false` | a Radio tab on a stream of its own, anywhere in its stream |
| `radio_password` | string | `--radio-password` | |

`kind: "rx888"` adds (its driver and firmware are built in; on Windows it
needs WinUSB, `--rx888-driver install`). Every band is cut out of its one
stream: 0-30.4 MHz at 64.8 MS/s, to 60.9 MHz (6 m too) at 129.6. `bands`
may be `"all"`:

| Key | Type | Option | |
|---|---|---|---|
| `serial` | string | `--rx888` | its serial number, as `--rx888-check` lists it, or `any` (the only one there is) (required) |
| `rate_msps` | number | `--rx888-rate` | `64.8` (default), `129.6` (with 6 m), `16.2` or `8.1` |
| `gain` | string | `--rx888-gain` | `agc` (default: its AGC), or the VGA's gain fixed, `"-25"` to `"34"` dB |
| `attenuation_db` | number | `--rx888-attenuation` | its attenuator, 0 to 31.5 (default 0) |
| `bias_tee` | bool | `--rx888-bias-tee` | power on its HF input, for an active antenna (default false) |
| `dither` | bool | `--rx888-dither` | the ADC's dither (default false) |
| `randomiser` | bool | `--rx888-no-randomiser` when `false` | the ADC's output randomiser (default true) |
| `firmware` | string | `--rx888-firmware` | an FX3 image of your own (default: the one built in) |
| `radio_tab` | bool | `--no-radio` when `false` | a Radio tab on a stream of its own, anywhere in its stream |
| `radio_password` | string | `--radio-password` | |

`kind: "perseus"` adds (its driver and firmware are built in; on Windows it
needs WinUSB, `--perseus-driver install`). A Perseus sends one stream, 2 MS/s
at most, 1.6 MHz of it used: one band, cut out of it as a stream of its own;
10 kHz to 40 MHz, so no 6 m. More bands than one stream holds are refused at
the start:

| Key | Type | Option | |
|---|---|---|---|
| `serial` | string | `--perseus` | its number, as `--perseus-check` lists it (`"1234"`), or `any` (the only one there is) (required) |
| `gain` | string | `--perseus-gain` | `agc` (default: the skimmer's AGC, moving its attenuator), or the attenuator fixed: `"0"`, `"10"`, `"20"` or `"30"` dB; each `+preamp` or not |
| `rate_ksps` | enum `auto` `125` `250` `500` `1000` `1600` `2000` | `--perseus-rate` | its stream's rate (default `auto`: 2000 with the AGC, else the slowest that holds the band) |
| `dither` | bool | `--perseus-dither` | the ADC's dither (default false) |
| `wideband` | bool | `--perseus-wideband` | its preselector bypassed (default false) |
| `radio_tab` | bool | `--no-radio` when `false` | a Radio tab on a stream of its own, anywhere in its stream |
| `radio_password` | string | `--radio-password` | |

`kind: "driver"` (Windows only) adds:

| Key | Type | Option | |
|---|---|---|---|
| `dll` | path | `--driver` | its Skimmer Server driver, `HermesIntf.dll` (required) |
| `low_streams` | bool | `--low-streams` | |
| `cwsl_blocks` | int 0-1024 | `--cwsl-blocks` after it | |
| `cwsl_suffix` | string | `--cwsl-suffix` | |

### `radio_defaults`

Only with `source.radios`: what every radio takes unless its own object says
otherwise (the command line's "before any radio").

| Key | Type | Option | |
|---|---|---|---|
| `mode` | enum | `--mode` before any radio | |
| `freq_calibration` | number or string | `--freq-calibration` before any radio | |
| `freq_calibration_since` | string | `--freq-calibration-since` before any radio | |
| `six_metres` | enum `cw` `whole` `off` | `--six-metres` before any radio | |
| `radio_tab` | bool | `--no-radio` before any radio when `false` | |
| `radio_password` | string | `--radio-password` before any radio | |
| `cwsl_blocks` | int 0-1024 | `--cwsl-blocks` before any radio | Windows |

### `capture`

| Key | Type | Option | |
|---|---|---|---|
| `record` | path | `--record` | also write the live IQ to this file, cf32 |
| `duration_s` | number | `--duration` | stop after this many seconds of IQ |

### `streams`

| Key | Type | Option | |
|---|---|---|---|
| `centre` | bool | `--centre-streams` | centre each band's streams on what they skim |
| `dc_guard` | bool | `--dc-guard` | blank the window centre (hardware with a DC spike) |

### `cw`

| Key | Type | Option | |
|---|---|---|---|
| `enabled` | bool | `--no-cw` when `false` | skim CW (default true) |
| `bands` | bands | `--cw` | CW on these bands only, each among `bands` (default all) |
| `nn` | bool | `--cw-nn` `on`/`off` | the CW neural network: each track read again by a network built in (default true) |
| `all_bands` | bool | `--all-bands` | skim the whole window, CW sub-band or not |
| `segments_khz` | band to `[low, high]` kHz | `--cw-segments` | CW segments of your own in place of the built-in ones, band by band (default the built-in ones) |
| `skim_digital` | bool | `--skim-digital` | skim the digital modes' windows too |
| `max_tracks` | int 128-2048 | `--max-tracks` | stations each stream reads at once |
| `noise_filter` | bool | `--no-noise-filter` when `false` | (default true) |
| `static_filter` | enum `full` `starts` `off` | `--static-filter` | (default full) |
| `preroll` | bool | `--no-preroll` when `false` | (default true) |
| `decoder.debounce` | number | `--debounce` | dits a key change must last; -1 follows the signal (default) |
| `decoder.narrow_hz` | number | `--narrow` | the second reading's filter width; 0 follows the speed (default) |
| `decoder.single` | bool | `--single` | read from the transform's bin alone |
| `decoder.beam` | bool | `--no-beam` when `false` | (default true) |

`segments_khz` names a band, or one of 10 m's and 6 m's two segments
(`"10:cw"`, `"10:beacons"`, `"6:cw"`, `"6:beacons"`), and gives its low and
high edge in kHz:

```json
"cw": {
  "segments_khz": {
    "160": [1800, 2000],
    "40": [7000, 7125],
    "10:cw": [28000, 28100]
  }
}
```

Each one replaces that segment alone: bands not named, and 10 m's other
segment, keep the built-in ones (`--help`'s, and the Config tab's CW
segments). A range may be anywhere within the band's edges in any IARU
region (band plans are not checked), at least 1 kHz wide; a band's two
segments may touch (10 m as one run, above) but not overlap. The digital
windows inside a segment stay unskimmed unless `skim_digital` is set. A
slip is refused with what was likely meant: MHz or Hz for kHz, the ends
swapped, a range in another band. Left out, `null` or `{}`, the built-in
segments are used, and they follow the skimmer's releases; a band taken out
of the object goes back to its built-in segment.

A wider segment can take more of a receiver's streams, and a radio's slices
or streams may not reach it all: what is not held is said at start (and by
the Config tab's editor before saving), and the Config tab's CW segments
shows what each segment's streams hold. With `CONFIG` in Docker, or any run
from a file, the segments are edited there, each with a Reset to the
built-in one.

### `spots`

| Key | Type | Option | |
|---|---|---|---|
| `validation` | enum `relaxed` `normal` `strict` | `--validation` | (default normal) |
| `de` | bool | `--no-de` when `false` | DE spots (default true) |
| `heard` | bool | `--no-heard` when `false` | blank-type spots of calls heard (default true) |
| `squelch_db` | int | `--squelch` | minimum SNR to spot (default 0) |
| `respot_min` | number | `--respot` | spot a station again only after this (default 10) |
| `hold_min` | number | `--spot-hold` | never the same call, mode and kHz within this, whatever spotted it; 0 none (default 5) |
| `self_spotting` | bool | `--self-spotting` | spot the station's own call (`station.call` and the reporters' calls), in any mode (default false: never, anywhere) |
| `bad_calls` | bool or path | `--bad-calls [FILE]` | calls never spotted, on RBN or anywhere else, whether `reporting.rbn` is on or not; `*` and `?` in it are wildcards. `true`: BadCalls.txt; a path: that file. Checked line by line and read again when it changes, as `data`'s files; one not there yet holds no calls until it is |

### `rtty`

| Key | Type | Option | |
|---|---|---|---|
| `enabled` | bool | `--no-rtty` when `false` | decode and spot RTTY (default true) |
| `bands` | bands | `--rtty` | RTTY on these bands only, each among `bands` (default all) |
| `segments_khz` | band to `[low, high]` kHz | `--rtty-segments` | where RTTY is spotted, your own in place of the built-in ones (each band's edges), band by band (default the built-in ones) |
| `filter` | bool | `--no-rtty-filter` when `false` | keep CW tracks off FSK (default true; RTTY needs it) |
| `max_channels` | int 1-1000 | `--max-rtty` | RTTY signals a band decodes at once (default 100) |
| `tens_hz` | bool | `--tens-hz` | spot frequencies to 10 Hz, as RTTY Skimmer Server's TensHz (default false: 100 Hz) |
| `contests` | path | `--rtty-contests` | the contests' CQ words and reports |

`segments_khz` is `cw.segments_khz`'s twin for RTTY: each band named, with
its low and high edge in kHz, is where RTTY is spotted on it:

```json
"rtty": {
  "segments_khz": {
    "20": [14080, 14100],
    "40": [7040, 7100]
  }
}
```

The bands not named keep the built-in segment, the whole band (2200 m and
630 m have none: no RTTY is spotted there). One range a band, anywhere
within the band's edges in any IARU region, at least 1 kHz wide; the
digital windows inside are never spotted, and a range all digital windows is
refused. Slips are refused as `cw.segments_khz`'s are. RTTY outside a
segment is still decoded and shown on the RTTY tab, but not spotted, and
the RTTY ranges RBN is told follow the segments. The CW segments place the
streams, never these: what of a segment no stream holds is said at start
(and by the Config tab's editor before saving), and the Config tab's RTTY
segments shows what each one's streams hold. Left out, `null` or `{}`, the
built-in segments are used; a band taken out of the object goes back to its
whole band.

### `jtty`

| Key | Type | Option | |
|---|---|---|---|
| `enabled` | bool | `--no-jtty` when `false` | (default true) |
| `bands` | bands | `--jtty` | its dials on these bands only (default all) |

### `psk`

Each mode is on by default, on the bands whose streams reach a PSK segment
already; given bands, streams are placed for it. `"none"` turns it off.

| Key | Type | Option | |
|---|---|---|---|
| `psk31.bands`, `psk63.bands`, `psk125.bands`, `qpsk31.bands` | bands | `--psk31`, `--psk63`, `--psk125`, `--qpsk31` | the bands the mode is decoded on; `"skimmed"` is the option with no list, `"none"` off (default: as `"skimmed"`, but never for another stream) |
| `segments_khz` | band to a list of `[low, high]` kHz | `--psk-segments` | where PSK is looked for, your own in place of a band's built-in ones (default the built-in ones) |
| `max_signals` | int 1-1000 | `--max-psk` | PSK signals a band decodes at once (default 50) |

```json
"psk": {
  "psk31": { "bands": "skimmed" },
  "psk63": { "bands": ["40", "20"] },
  "segments_khz": {
    "20": [[14070, 14080]],
    "40": [[7040, 7044], [7070, 7074]]
  }
}
```

A band named in `segments_khz` has only what is given for it, any number of
ranges (a single one may be written `[14070, 14080]`); the others keep the
built-in ones, and a band taken out goes back to its own. Each lies within
the band's edges, is at least 1 kHz wide and overlaps no other of the band.
A band's streams take them in; what of one none can hold is said at start
(and by the Config tab's editor before saving). Left out, `null` or `{}`, the
built-in segments are used. With no mode on they have no effect.

### `digital`

| Key | Type | Option | |
|---|---|---|---|
| `dials` | list of dials, or `"defaults"` | `--digital-dials` | every FT8, FT4, FT2 and JS8 dial, in place of the built-in ones (default the built-in table) |

Each dial is `{ "mode": "FT8", "khz": 14074, "depth": "deep" }`: `mode` FT8,
FT4, FT2 or JS8; `khz` the dial frequency in kHz; `depth` (`fast`, `normal`
or `deep`, not for JS8) that dial's own, else its mode's (`ft.ft8.depth`).

Once given, the list is **the whole table**: a mode with no dials in it has
none, and `[]` has no digital dials at all. Left out, or `null`, the
built-in table is used, and it follows the skimmer's releases. Which bands
are decoded is still `ft.ft8.bands` and the rest. A dial in no amateur band,
or that no stream holds, stays in the table but is not decoded, and the run
still starts: the Config tab's Digital dials shows each dial and why it is
not decoded. Editing the table there writes it whole into the file. WSPR's
and FST4W's dials are fixed for now.

### `ft.ft8`, `ft.ft4`, `ft.ft2`

The same keys in each.

| Key | Type | Option | |
|---|---|---|---|
| `bands` | bands | `--ft8`, `--ft4`, `--ft2` | the bands decoded; `"skimmed"` is the option with no list (default none) |
| `depth` | enum `fast` `normal` `deep` | `--ft8-depth`, `--ft4-depth`, `--ft2-depth` | the dials without their own (`digital.dials`) (default normal) |
| `threads` | int 1-64 | `--ft8-threads`, `--ft4-threads`, `--ft2-threads` | decodes at once (default half the cores, 2-4) |
| `program` | bool | `--ft8-jt9`, `--ft4-jt9`, `--ft2-jt9` | decode with `programs.jt9`, not built in |
| `nn` | string | `--ft8-nn` | FT8 only: a neural soft demodulator, `"on"` (the default: the built-in model), `"off"`, or an `.onnx` model's path; built in, nothing to install |
| `nn_level` | int 1-2 | `--ft8-nn-level` | FT8 only, with `nn`: 2 tries harder, more decodes for more CPU (default 1) |

### `ft.msk144`

MSK144, the meteor-scatter mode, on 6 m (50.260 and 50.380 MHz): built in
only, never to RBN.

| Key | Type | Option | |
|---|---|---|---|
| `bands` | bands | `--msk144` | the bands decoded (`["6"]`); `"skimmed"` is the option with no list: 6 m, 4 m, 2 m and 70 cm where skimmed (default none) |
| `depth` | enum `fast` `normal` `deep` | `--msk144-depth` | fast single pings only; deep also averages frames (default deep) |
| `threads` | int 1-64 | `--msk144-threads` | decodes at once (default half the cores, 2-4) |

### `js8`

| Key | Type | Option | |
|---|---|---|---|
| `bands` | bands | `--js8` | the bands decoded; `"skimmed"` the option with no list (default none) |

### `wspr`

WSPR and FST4W. `bands` takes three shapes:

- a band list, or a word (rule 7: `"all"`, `"none"`, `"skimmed"`): each band
  decodes `default_modes`, unless `band_modes` gives it its own;
- an object, band to its own modes: the bands decoded are its keys, and a
  band given `null` takes `default_modes`.

```jsonc
"bands": ["40", "20"]                                    // the default modes on each
"bands": { "20": ["WSPR"], "80": ["FST4W-300"] }         // each band its own
"bands": { "20": null, "80": ["FST4W-300"] }             // 20 m the default modes
"bands": "all", "band_modes": { "2200": ["FST4W-900"] }  // every band; 2200 m its own
```

| Key | Type | Option | |
|---|---|---|---|
| `bands` | bands, or object band → modes | `--wspr`, and `--wspr-modes`' band lists | the bands decoded (default none) |
| `default_modes` | array of modes, or `"all"` | `--wspr-modes`' list for every band | (default WSPR, FST4W-120, FST4W-300; 2200 m and 630 m add FST4W-900 and -1800) |
| `band_modes` | object band → modes | `--wspr-modes`' band lists | a band's own modes, when `bands` is a list or a word; not a band that `bands` (an object) gives already |
| `depth` | enum `fast` `normal` `deep` | `--wspr-depth` | (default deep) |
| `threads` | int 1-64 | `--wspr-threads` | |
| `noise_cal_db` | number, or object band → number | `--wspr-noise-cal` | dBFS/Hz to dBm/Hz: one for every band, or band by band (`"default"` for the rest) |
| `wsprd_args` | string | `--wsprd-args` | wsprd's flags instead of `depth`'s |
| `fst4w.threads` | int 1-64 | `--fst4w-threads` | |
| `fst4w.spread` | enum `fast` `exact` `off` | `--fst4w-spread` | (default fast) |
| `fst4w.program` | bool | `--fst4w-jt9` | decode FST4W with `programs.jt9` |

Modes are named as the Spots tab and wsprnet name them: `WSPR`, `WSPR-15`,
`FST4W-120`, `FST4W-300`, `FST4W-900`, `FST4W-1800`. The command line's short
names (`W2`, `W15`, `F2`, `F5`, `F15`, `F30`) are taken too. Band names are
`--wspr`'s (`80eu` and `60eu` are the second dials; they take `80`'s and
`60`'s modes unless named).

### `programs`

| Key | Type | Option | |
|---|---|---|---|
| `jt9` | path | `--jt9` | the jt9 program, for the `program: true` decoders (default /usr/bin/jt9) |
| `wsprd` | path | `--wsprd` | decode WSPR with this wsprd program instead of the built-in one |

### `reporting.rbn`

| Key | Type | Option | |
|---|---|---|---|
| `enabled` | bool | `--rbn` | report spots to the Reverse Beacon Network |
| `dry_run` | bool | `--rbn-dry-run` | sign on and judge spots, upload none |
| `call` | string | `--rbn-call` | the call RBN knows this skimmer by |
| `modes` | list | `--rbn-modes` | the modes whose spots go to RBN, of `"cw"`, `"rtty"`, `"psk31"`, `"psk63"`, `"psk125"`, `"ft8"`, `"ft4"` (default all; at least one) |
| `patt3ch` | bool | `--no-patt3ch` when `false` | only calls of RBN's shapes (default true) |
| `wsjtx` | array of `{ "port": int, "calibration": number }` | `--wsjtx PORT[:CAL]`, repeated | WSJT-X UDP sources of FT8/FT4 CQs |
| `local_telnet_port` | int | `--agg-telnet` | the reporter's local-user telnet, as Aggregator's 7550 |
| `watch` | bool | `--rbn-watch` | this skimmer's accuracy on RBN, on the web page's RBN Watch tab: RBN's CW feed read (logged in as `call`, else `station.call`) and our busted calls and bust rate set beside RBN's (default false) |

### `reporting.pskreporter`

| Key | Type | Option | |
|---|---|---|---|
| `enabled` | bool | `--pskreporter` | |
| `call` | string | `--psk-call` | |
| `antenna` | string | `--pskreporter-antenna` | |
| `server` | string | `--pskreporter-server` | `host:port` |

### `reporting.spot_stream`

| Key | Type | Option | |
|---|---|---|---|
| `enabled` | bool | `--no-spot-stream` | every validated spot, as heard, to the spot stream's server (default true; live input only) |
| `server` | string | `--spot-stream` | the server's URL (default `https://cluster.ubersdr.org`) |

### `reporting.wsprnet`

| Key | Type | Option | |
|---|---|---|---|
| `enabled` | bool | `--wsprnet` | upload WSPR and FST4W spots |
| `call` | string | `--wsprnet-call` | |
| `server` | string | `--wsprnet-server` | |

### `reporting.wsjtx_out`

| Key | Type | Option | |
|---|---|---|---|
| `to` | string | `--wsjtx-out` | `host:port` (or `[ipv6]:port`, a multicast group) |
| `id` | string | `--wsjtx-out-id` | |
| `ttl` | int 1-255 | `--wsjtx-out-ttl` | |

### `reporting.mqtt`

MQTT: to a broker of your own (every spot and the figures), and through an
UberSDR receiver whose addon the skimmer is (the figures alone). Either needs
the web page (`web.port` not 0).

| Key | Type | Option | |
|---|---|---|---|
| `broker` | string | `--mqtt` | `mqtt://host[:port]` or `mqtts://host[:port]`; none: off |
| `user` | string | `--mqtt-user` | |
| `password` | string | `--mqtt-password` | |
| `topic` | string | `--mqtt-topic` | the topics' prefix (default `ubersdr-skimmer/CALL`) |
| `home_assistant` | bool or string | `--mqtt-ha [PREFIX]` | `true`: Home Assistant discovery under `homeassistant`; a string: under that prefix |
| `insecure` | bool | `--mqtt-insecure` | the broker's TLS certificate not checked |
| `ubersdr` | bool or string | `--mqtt-ubersdr [URL]` | `true`: the health and RBN Watch's figures (never spots) through UberSDR's addon ingest port, port 6926 on `source.ubersdr.url`'s host; a string: that port's URL |

```json
"reporting": {"mqtt": {"broker": "mqtts://broker.lan", "user": "skimmer", "password": "...", "home_assistant": true}}
```

### `qrz`

| Key | Type | Option | |
|---|---|---|---|
| `enabled` | bool | `--no-qrz` when `false` | any lookups at all, the UberSDR's too (default true) |
| `user` | string | `--qrz-user` | QRZ.com XML login |
| `password` | string | `--qrz-password` | |
| `validate` | bool | `--qrz-validate` | spot only calls QRZ.com knows |

### `telnet`

| Key | Type | Option | |
|---|---|---|---|
| `port` | int | `--telnet` | CW's port; RTTY's, JTTY's and every mode's (PSK's too) are the next three; 0 none (default 7300 live) |

### `web`

| Key | Type | Option | |
|---|---|---|---|
| `port` | int | `--web` | the web page; 0 none (default 9101 live) |
| `root` | path | `--web-root` | serve a built `web/dist` instead of the one built in |

### `admin`

The web page's admin: the first-time setup's wizard sets the password; with
one, a run from a config file can be edited on the Config tab, and any run
restarted.

| Key | Type | Option | |
|---|---|---|---|
| `password_hash` | string | `--admin-password-hash` | the admin password's hash, as `ubersdr-skimmer --hash-password` prints it (`pbkdf2-sha256$...`); none: no admin |
| `allow` | list of strings | `--admin-allow` | addresses and CIDR ranges (IPv4, IPv6) admin is allowed from, `["192.168.1.0/24", "10.8.0.5"]`; empty or left out: any address, with the password. Behind UberSDR's proxy, the address it names (`X-Real-IP`) |

### `output`

What goes to stdout.

| Key | Type | Option | |
|---|---|---|---|
| `json` | bool | `--json` | spots as JSON lines |
| `tracks` | bool | `--tracks` | every station's text as it changes, instead of spots |

`output.compare` (`--compare`) was taken out on 2026-11-20: a file that has it
still starts, with the key left out and a line in the log saying so. The RBN
Watch tab (`reporting.rbn.watch`) does more.

### `data`

| Key | Type | Option | |
|---|---|---|---|
| `fetch` | bool | `--no-fetch` when `false` | fetch the lists live (default true) |
| `cty` | path | `--cty` | cty.dat |
| `scp` | path | `--scp` | MASTER.SCP |
| `calls` | path | `--calls` | the calls heard on the air, `CALL<tab>N` |
| `bcn` | path | `--bcn` | RBN's beacon list, bcn.csv: yours, used always and never fetched over |
| `patt3ch` | path | `--patt3ch` | RBN's call shapes, patt3ch.lst: yours, used always and never fetched over |

Each file named here (and `rtty.contests`, `spots.bad_calls`) is
checked line by line before the start (one that does not read stops it,
and the Config tab's check refuses it, saying which line) and read again
whenever it changes on disk; a change that does not read keeps the copy in
use. The README's "Your own reference files" has the rules.
| `clear_cache` | bool | `--clear-cache` | empty the cache first, **every start** while it is set: for one start, use the command line |

## Examples

### WSPR on 40 m and 20 m, FST4W on 40 m and 80 m

```json
{
  "version": 1,
  "station": { "call": "MM9PSY", "locator": "IO86ha" },
  "source": { "ubersdr": { "url": "http://ubersdr:8080", "bands": ["80", "40", "20"] } },
  "wspr": {
    "bands": {
      "20": ["WSPR"],
      "40": ["WSPR", "FST4W-120", "FST4W-300", "FST4W-900", "FST4W-1800"],
      "80": ["FST4W-120", "FST4W-300", "FST4W-900", "FST4W-1800"]
    }
  },
  "reporting": { "wsprnet": { "enabled": true } }
}
```

is `--wspr 20,40,80 --wspr-modes "20:W2 40:W2,F2,F5,F15,F30 80:F2,F5,F15,F30"`.

### FT8 on a DXpedition's dial too

```json
{
  "version": 1,
  "source": { "ubersdr": { "url": "http://ubersdr:8080", "bands": ["40", "20"] } },
  "digital": {
    "dials": [
      { "mode": "FT8", "khz": 7074 },
      { "mode": "FT8", "khz": 14074, "depth": "deep" },
      { "mode": "FT8", "khz": 14080, "depth": "normal" },
      { "mode": "FT4", "khz": 14080 }
    ]
  },
  "ft": { "ft8": { "bands": "skimmed" }, "ft4": { "bands": ["20"] } }
}
```

is `--digital-dials FT8:7074,FT8:14074:deep,FT8:14080:normal,FT4:14080 --ft8 --ft4 20`:
FT8 on 7.074, 14.074 (deep) and 14.080 (normal), and FT4 on 14.080. No
other FT8, FT4, FT2 or JS8 dial exists for this run.

### The UberSDR addon, everything on

```json
{
  "version": 1,
  "source": {
    "ubersdr": {
      "url": "http://ubersdr:8080",
      "mode": "iq192",
      "bands": ["2200", "630", "160", "80", "60", "40", "30", "20", "17", "15", "12", "10", "6"]
    }
  },
  "ft": {
    "ft8": { "bands": "all", "depth": "deep", "threads": 2 },
    "ft4": { "bands": "all", "depth": "deep", "threads": 2 },
    "ft2": { "bands": "all", "depth": "deep", "threads": 2 }
  },
  "js8": { "bands": "all" },
  "wspr": { "bands": ["2200", "630", "160", "80", "60", "40", "30", "20", "17", "15", "12", "10", "6"],
            "default_modes": "all", "threads": 2, "fst4w": { "threads": 2 } },
  "reporting": {
    "rbn": { "enabled": true },
    "pskreporter": { "enabled": true },
    "wsprnet": { "enabled": true }
  },
  "telnet": { "port": 7300 },
  "web": { "port": 6101 },
  "qrz": { "user": "MM3NDH", "password": "..." }
}
```

### Two HPSDR radios and their defaults

```json
{
  "version": 1,
  "station": { "call": "MM9PSY" },
  "radio_defaults": { "mode": "iq192", "freq_calibration": "+0.5ppm" },
  "source": {
    "radios": [
      { "kind": "hpsdr", "address": "192.168.9.67", "bands": ["160", "80", "40"] },
      { "kind": "hpsdr", "address": "192.168.9.68", "bands": ["30", "20", "17", "15"],
        "attenuator_db": 10, "freq_calibration": 1.0000012 }
    ]
  }
}
```

is `--mode iq192 --freq-calibration +0.5ppm --hpsdr 192.168.9.67 --bands 160,80,40
--hpsdr 192.168.9.68 --bands 30,20,17,15 --hpsdr-att 10 --freq-calibration 1.0000012`:
the second radio's own calibration, the first the default.

### A radiod with a fixed gain

```json
{
  "version": 1,
  "source": {
    "radios": [
      { "kind": "ka9q", "status": "hf-status.local", "bands": ["40", "20"],
        "agc": { "on": false, "gain_db": 20 } }
    ]
  }
}
```

### A KiwiSDR, every band whole at 14 bits

The KiwiSDR must be running [kiwi-offload](https://github.com/madpsy/kiwi-offload/),
which replaces its stock firmware and software: a KiwiSDR on its stock
software cannot be used.

```json
{
  "version": 1,
  "station": { "call": "MM9PSY", "locator": "IO86ha" },
  "source": {
    "radios": [
      { "kind": "kiwi", "host": "kiwisdr.local", "bands": "all", "bits": 14 }
    ]
  }
}
```

Region 1's edges (by the locator) at 14 bits take about 79 of the Kiwi's
87 Mbit/s; region 2's would not fit, and the start would say that 12 bits
or `"width": "skimmed"` does.

### A Hermes Lite 2 on a GPSDO's 10 MHz

The HL2 must be running hermeslite2's kiwi-offload gateware
(`hl2b5up_ko.rbf`). Every band from 160 to 10 m, one receiver each, its
clock from the 10 MHz on CL1, passed on to another HL2 as 76.8 MHz on CL2:

```json
{
  "version": 1,
  "station": { "call": "MM9PSY", "locator": "IO86ha" },
  "source": {
    "radios": [
      { "kind": "hl2", "host": "192.168.9.75", "bands": "all",
        "reference": { "in": "10m", "out": "76.8m" } }
    ]
  }
}
```

About 49 Mbit/s. A reference that does not hold (none on CL1, or the ADC's
rate wrong) puts its clock back on the crystal and is tried again after a
minute, doubling to 30.

### An SDRplay RSP, and an RSPduo's two tuners

One RSP1A skimming 30 and 20 m (one window at 14 bits), on the skimmer's
own AGC:

```json
{
  "version": 1,
  "station": { "call": "MM9PSY", "locator": "IO86ha" },
  "source": {
    "radios": [
      { "kind": "sdrplay", "rsp": "1A0001", "bands": ["30", "20"] }
    ]
  }
}
```

An RSPduo, 40 m on tuner 1's Hi-Z input and 20 m on tuner 2:

```json
{
  "version": 1,
  "station": { "call": "MM9PSY", "locator": "IO86ha" },
  "source": {
    "radios": [
      { "kind": "sdrplay", "rsp": "223408D934:1", "bands": ["40"], "antenna": "hiz" },
      { "kind": "sdrplay", "rsp": "223408D934:2", "bands": ["20"] }
    ]
  }
}
```

`ubersdr-skimmer --sdrplay-check` says whether the API, its service and
the RSPs are all there, and streams each for a moment.

### An Airspy HF+

One HF+ on 20 m, its attenuator at 6 dB and its preamp on:

```json
{
  "version": 1,
  "station": { "call": "MM9PSY", "locator": "IO86ha" },
  "source": {
    "radios": [
      { "kind": "airspyhf", "serial": "3652DC2D6A7ED4BD", "bands": ["20"], "gain": "6+preamp" }
    ]
  }
}
```

`ubersdr-skimmer --airspyhf-check` says whether each HF+ is on USB, may be
opened, and its firmware and rates, and streams each for a moment.

### An Airspy R2 or Mini

A Mini on 2 m, at a fixed gain:

```json
{
  "version": 1,
  "station": { "call": "MM9PSY", "locator": "IO86ha" },
  "source": {
    "radios": [
      { "kind": "airspy", "serial": "any", "bands": ["2"], "gain": "14" }
    ]
  }
}
```

`ubersdr-skimmer --airspy-check` says whether each one is on USB (on
Windows, with WinUSB on it), may be opened, and its firmware and rates, and
streams each for a moment.

### An RTL-SDR

An RTL-SDR Blog V4 on 20 m, powering an active antenna:

```json
{
  "version": 1,
  "station": { "call": "MM9PSY", "locator": "IO86ha" },
  "source": {
    "radios": [
      { "kind": "rtlsdr", "serial": "any", "bands": ["20"], "bias_tee": true }
    ]
  }
}
```

`ubersdr-skimmer --rtlsdr-check` says whether each dongle is on USB (on
Windows, with WinUSB on it), may be opened, and its tuner, and streams each
for a moment.

### An RX888

An RX888 MkII at 129.6 MS/s, every band from 160 m to 6 m, with its clock
corrected:

```json
{
  "version": 1,
  "station": { "call": "MM9PSY", "locator": "IO86ha" },
  "source": {
    "radios": [
      { "kind": "rx888", "serial": "any", "bands": "all", "rate_msps": 129.6, "freq_calibration": 1.0000021 }
    ]
  }
}
```

`ubersdr-skimmer --rx888-check` says whether it is on USB (on Windows, with
WinUSB on it), checks the firmware, opens it (loading its firmware if it is
in its bootloader) and streams from it for a moment.

### A Perseus

A Microtelecom Perseus on 40 m, its attenuator fixed at 10 dB:

```json
{
  "version": 1,
  "station": { "call": "MM9PSY", "locator": "IO86ha" },
  "source": {
    "radios": [
      { "kind": "perseus", "serial": "1234", "bands": ["40"], "gain": "10" }
    ]
  }
}
```

`ubersdr-skimmer --perseus-check` says whether each Perseus is on USB (on
Windows, with WinUSB on it) and may be opened, and its number, and streams
each for a moment.

### A recording, offline

```json
{
  "version": 1,
  "source": { "input": { "file": "recordings/20m.cf32", "rate_hz": 192000, "freq_hz": 14100000 } },
  "output": { "json": true }
}
```

## Errors

Every error names the file, the key, the option it stands for and what is
wrong, and the skimmer exits 2 without starting:

```
config.json: source.radios[1].attenuator_db (--hpsdr-att): 0-31 dB
config.json: cw.max_track: no such key (did you mean max_tracks?)
config.json: telnet.port: a number, not a string
config.json: source: one of ubersdr, input or radios, not two
config.json: source.radios[0].agc.gain_db: a ka9q radio's key, not an hpsdr radio's
config.json: line 12, column 5: expected ',' or '}'
```

Checks of the whole (one source; RBN, PSK Reporter and the FT decoders need
live input; a band on two radios) are the command line's, worded as the
command line words them, with the key that set the option.

## Making a file from a command line

```
ubersdr-skimmer --write-config [PATH] --url http://ubersdr:8080 --bands all --rbn ...
```

checks the options as a run would, writes them as a file and exits (no
PATH: the default location). It writes only what was given; with `--all`
every key, the ones not given `null`. It never overwrites a file unless
`--force` is given too (`--all` and `--force` come after PATH, before the
options; on Linux the file is made readable by its owner alone). A running
skimmer's settings, however it was
started, are also on its Config tab (`/api/config.json`).

## Docker

The image keeps taking its settings from the environment (`docker-compose.yml`'s
`environment:`, made into options by the entrypoint). To use a file instead:

```yaml
    environment:
      CONFIG: "/data/config/ubersdr-skimmer/config.json"
    volumes:
      - ./cache:/data/cache
      - ./config:/data/config
```

With `CONFIG` set, the entrypoint runs `--config "$CONFIG"` and every other
setting variable is ignored (it says so if any are set). The file is then
`./config/ubersdr-skimmer/config.json` beside the compose file, kept across
updates as the cache is.

## The Config tab

- It shows every setting the file (or the command line) can give: each key
  of this reference is a row, with the value the run took, given or the
  default. Rows of a feature that is off are left out (FT8's depth while FT8
  is off); a test keeps the tab and this reference in step.
- Its first rows say where the settings came from (the command line, or the
  file) and where the default file is; above them, Edit, Restart or why not
  (see [Setting it up from the web page](#setting-it-up-from-the-web-page)).
- Each row shows the file's key beside the option and the environment
  variable (`reporting.rbn.call` beside `--rbn-call` and `RBN_CALL`).
- **Download these settings as config.json**, at the foot of the tab, gives
  the running settings as a file, however the skimmer was started, with every
  password left out (null, and a `_passwords` note saying so): the page is
  open to anyone who can reach it. Put the passwords back, and it is a file
  to start with `--config`.

## Setting it up from the web page

**The first time** (no arguments, no file): the page on port 9101 is a
setup wizard.

1. **An admin password**, twice, or **Generate one** (20 random characters)
   and **Copy** it. It protects the settings from then on. Until it is set,
   only a client on a private address (10/8, 172.16/12, 192.168/16, the host
   itself, IPv6 ULA and link-local) may set it; a visitor from anywhere else
   sees how to set the skimmer up instead.
2. **The source:** **Scan the network** finds UberSDR receivers (mDNS), each
   a card with its name, calls, location, sessions free, IQ modes, what it
   tunes and whether it skims CW already; or HPSDR radios (discovery), each
   with its receivers and state, each with its **Add this** button. An
   address can be typed in instead (a receiver's **Read it** shows its
   card), and ka9q-radio or a recording given by hand. One added,
   **+ Add another radio** adds the next, of any kind, beside it: see
   [Several radios](#several-radios-added-swapped-and-removed). On Windows, **A radio's driver
   (DLL)** lists the DLLs in the program's folder, the working folder and
   CW Skimmer Server's (Program Files and its user data), or a folder or file
   given by its whole path. Each is read first, never loaded: a Skimmer
   Server SDR driver is a DLL for x86 or x64 exporting GetSdrInfo, StartRx,
   StopRx and SetRxFrequency, and every DLL it imports must be found where
   Windows will look when it is loaded (beside it, and those beside it in
   turn; the system folder for its architecture, SysWOW64 for a 32-bit one;
   the Windows folder; PATH). Only those can be added. Added, or on
   **Test**, it is loaded in a process of its own (the 32- or 64-bit host,
   in its folder, ended with the skimmer) and asked what it is: its
   GetSdrInfo, never its StartRx, the process ended straight after. That
   gives the radio's name, receivers and rates, kept for that version of the
   file; a driver this skimmer is running is never loaded twice. The check
   refuses a `dll` that is no driver, needs a DLL not found, or will not
   load (with why, at its key), and fits the bands to the receivers as a
   start does. IQ modes go to iq192, Skimmer Server's widest. A radio not
   connected shows only at the start.
   An **SDRplay RSP** is looked for at once: the skimmer's SDRplay check, its
   layers (the RSP on USB, the SDRplay API, its service, the RSPs it lists)
   shown with what fixes one that fails. Each RSP is a card: an RSPduo's
   tuners free or not, and **Use** (not used, tuner 1, tuner 2, or both:
   two radios, one band each; the only RSP found, free, is used at once,
   on 30 and 20 m); its antenna input where it has more than one;
   **Test** streams from it for two seconds, where its bands are, and says
   the level (a very quiet one asks whether the antenna is on that input).
   One this run skims with shows as such, and is not tested.
   A **Hermes Lite 2** (kiwi-offload gateware): its address, **Test** (its
   discovery: nothing on the radio changes), and its **Clock**: the
   reference (its crystal, 10 MHz on CL1, or another HL2's 76.8 MHz on CL1),
   CL2's output (off, 10 or 76.8 MHz), and whether the clock is left as it
   is when the skimmer stops (`reference.in`, `reference.out`,
   `reference.keep`); and its **Filter board**, for an N2ADR board if one is
   fitted: automatic (the default, picked from the bands, the step saying what
   it switches in for the bands chosen), none, or the high-pass filter only
   (`filter`).
   An **Airspy HF+** likewise: the skimmer's HF+ check, its layers (the HF+
   on USB, whether this user may open it, its firmware and rates), and a
   card for each HF+ (in use by another program or not, its firmware, the
   widest band it holds), **Use** (the only one found, free, is used at
   once, on 20 m) and **Test**. An **Airspy R2 or Mini** likewise (its model
   and firmware; used on 10 m), with its **Bias tee**, and on Windows
   **Install the driver**. An **RTL-SDR** likewise: its check's layers,
   a card for each dongle (its tuner and how it reaches HF), **Use**, its
   **Bias tee** (`bias_tee`) and **Test**; on Windows, **Install the
   driver** when a dongle has no WinUSB on it (Windows asks for an
   administrator's permission). A **Perseus** likewise, with its **Preamp**
   (`gain`).
3. **Bands**, 6 m; each radio's own, where there are several: a band is
   skimmed by one of them, and one clicked that another has moves. An HF+,
   an Airspy, an RTL-SDR and a Perseus have one band: another clicked takes its place. An RSP's bands
   must lie in one window of it: the bands that would not, with those
   chosen, are greyed, and one clicked changes to a window that holds it
   (said); the window planned is said (its edges and bits), or why none
   holds the bands; and the groups one window holds are offered, each a
   click. A decoder's bands, with only RSPs, are theirs: a band no RSP
   skims cannot be added to one.
4. **Decoders:** CW, RTTY, JTTY; PSK31, PSK63, PSK125, QPSK31, FT8, FT4,
   FT2, JS8, WSPR off, on the skimmed bands, every band or chosen ones; WSPR's modes.
5. **Station**, filled in from the receiver chosen if asked.
6. **Reporting:** RBN, PSK Reporter, WSPRnet; QRZ.com.
7. **Services:** the telnet and web ports; the addresses admin is allowed from.
8. **Review:** the file, the command line it stands for, and the check
   (as a start from it would be); **Save and start** writes it, and the
   skimmer starts from it (on the web port it says, which the page follows).

**Next** checks the settings so far, and goes on only without errors of that
step or one before; each is shown at its field. The check is a start's: the
file read and its options checked, then every stream planned with the
hardware as it is. That is the receiver's range, each HPSDR radio's
receivers and highest frequency, and radiod's front end: what the page
scanned, and for what it did not, asked by the skimmer then. A file the
wizard saves starts. What that means at each step:

- A radio whose bands need more receivers than it has (the 10 m beacons and
  the decoders' dials take streams of their own) is said at Bands, with a
  wider IQ mode offered when it is iq48 or iq96.
- A radio or radiod that does not answer is refused at its address; a
  receiver whose description cannot be read is not (a start goes on without
  its range).
- A band a radio or receiver cannot tune is not offered (6 m on a Hermes
  Lite 2, or on a receiver to 30 MHz, or with 6 m off), nor are WSPR's 22 and
  8 m, which need a stream given by its centre (All settings).
- A decoder's **every band** is written as the bands that can be skimmed,
  each added to the bands skimmed where it is not.
- With a recording, FT8, FT4, FT2, JS8 and WSPR (cut by the clock) and the
  reporters are not offered; WSPRnet needs WSPR on.
- A source still to be filled in says what it needs at its field (the
  receiver's address, the recording's file, a radio's bands).

**After that**, the Config tab of a skimmer run from a config file has
**Edit settings** (and **Add or change radios**, the same with the choice of
a new radio open): the admin password, then the same sections, **All
settings** (every key of this reference, each with its `--help`), and the
file as **JSON**. Each change is checked a moment later, each refusal shown
at its key; **Save and restart** writes the file and restarts the skimmer
from it. **Restart** alone is there too, and **Change admin password**: the
current password and a new one, saved in the file at once, without a
restart, every other logged-in page logged out. (Run from options, it says
how instead: a new `--hash-password` hash for `--admin-password-hash`.) The file
this run started from checks good as it is: the radios it is streaming from
(which answer no discovery while it does) are taken as they answered at its
start.

### Several radios: added, swapped and removed

The Source section, in the wizard and in Edit settings, lists every source:
the UberSDR receiver (one at most) and each radio (as many as you have, of
any kinds together), with the bands it skims. Nothing done to one touches
another, but for a band moved between them. Each has:

| Button | What it does |
|---|---|
| **Bands** | the bands it skims, each on or off by a click. One marked `R1` or `Rx` is radio 1's or the receiver's: a click moves it here, off the other. **Add every free band** takes those no source has, **Take every band off** leaves it with none |
| **Settings** | its own settings: its address or serial, antenna, gain, clock and the like |
| **Swap** | puts another radio, of any kind, in its place: the new one takes its bands, as many as it can tune and hold (what it cannot is said). One of the same kind keeps how the bands are streamed (a Kiwi's bits and width); the old one's gain, antenna, bias tee, clock input and calibration are left behind, and said |
| **Remove** | takes it out; the bands no source skims then are said |

**+ Add another radio** asks what kind it is, then finds it as the first was
found. The new one starts on a free band, or on every free one where it can
hold them; where all are taken it starts with none, and a band is given to
it by a click. What each step did is said at the top, with **Undo**. A radio
with no band is refused until it has one or is removed, and so is a decoder
left on a band nothing skims: **Stop decoding there** takes those off.

USB radios of one kind (two RTL-SDRs) are told apart by serial. A first one
set as `any` is given its serial when a second is added; where the skimmer
cannot tell which it is, the page asks. Two radios on the same Skimmer Server
driver need a copy of the DLL each (HermesIntf's with its radio's IP address
in the name, e.g. `HermesIntf_192.168.1.50.dll`). Nothing is changed until
**Save and restart**.

A source that does not answer as the skimmer starts (off, unplugged, in use
elsewhere) does not hold up the others: they skim, its bands are skipped, and
a red notice on every tab says which, why and which bands, until it answers
and the skimmer restarts by itself to use it. Meanwhile the file can be edited
and saved, the check only warning that it is missing; a radio just added, or
one whose address was changed, must answer to be saved.

A skimmer run from options (any argument on the command line, or Docker's
variables) never shows the wizard and is never edited here: its settings are
where its options are (in Docker, the compose file). Without
`--admin-password-hash` the page refuses every admin action; with it, Restart
is the only one.

- Once a password is set, any address may log in, unless `admin.allow` names
  the ones that may (a save that would leave out the address saving it is
  refused). Five wrong passwords a minute from an address lock it out for a
  minute; each login and failure is logged with its address.
- Behind UberSDR's addon proxy, the client's address is the one the proxy
  names (`X-Real-IP`); a header from a public address is never believed.
- Over plain HTTP the password crosses the network as typed: the login says
  so.
- Passwords stored never reach the page: they show as set, and are kept
  unless typed anew.

## Versions of the file

`"version": 1` is this layout. A release that renames or moves a key raises
the version and still reads older files, saying at start which keys moved
(`config.json: version 1: cw.decoder.beam is now ...; write the file again
with --write-config`). A key is never given a new meaning under its old
name, and no key is removed without a version that reads it. A file of a
version newer than the program knows is an error: the program is older than
the file.
