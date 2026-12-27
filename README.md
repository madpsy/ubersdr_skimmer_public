# ubersdr_skimmer

A wideband CW skimmer addon for [UberSDR](https://ubersdr.org) receivers. It
takes one wide IQ stream per band straight from the receiver, finds every CW
signal in them and reads them all at once, then spots them as CW Skimmer
Server does: on a DX-cluster telnet port, and optionally to the Reverse
Beacon Network as RBN Aggregator does (on by default) and to PSK Reporter
(off by default). A live web page shows it at work.

> **No WSJT-X needed.** FT8, FT4, FT2, WSPR and FST4W need nothing
> installed: WSJT-X's FT8 and FT4 decoders, WSJT-X improved's FT2,
> `wsprd` and jt9's FST4W decoder are built in (see
> [WSPR, built in](#wspr-built-in) and
> [FT8, FT4 and FT2, built in](#ft8-ft4-and-ft2-built-in)). Only the
> options that run WSJT-X's `jt9` program instead (`--ft8-jt9`,
> `--ft4-jt9`, `--ft2-jt9`, `--fst4w-jt9`) need it installed, and for FT2
> it must be [WSJT-X improved](https://sourceforge.net/projects/wsjt-x-improved/)'s
> (the normal WSJT-X has no FT2). The container has WSJT-X improved
> 3.1.0's `jt9` for them.

It reads more than CW, and `CW: "false"` turns CW off and leaves the rest
running (a list of bands, e.g. `CW: "40,20"`, skims CW on those alone):

- **RTTY**: every 45.45 baud, 170 Hz RTTY signal in the bands is decoded,
  its text shown live on the web page's RTTY tab, and the calls it sends are
  spotted as RTTY Skimmer Server does: on the next telnet port (7301), to RBN
  as RTTY and, when on, to PSK Reporter. `RTTY: "false"` turns it off;
  a list of bands, e.g. `RTTY: "20,15"`, decodes it on those alone.
  Spot frequencies are to 100 Hz; `RTTY_TENS_HZ: "true"` makes them 10 Hz
  (`14083.45`), as RTTY Skimmer Server's `TensHz`.
- **JTTY**: WSJT-X 3.2's JTTY is decoded on its dials (7.090, 14.090, 21.090
  and 28.090 MHz) wherever a band's stream covers one, a port of WSJT-X's
  own receiver. Each signal's messages show live on the web page's JTTY tab,
  with the calls heard and who they worked; the calls go to PSK Reporter when
  that is on and to telnet port 7302 (not to RBN). `JTTY: "false"` turns it off.
- **PSK31, PSK63, PSK125 and QPSK31**: looked for where they are worked on
  each band skimmed, contests too (20 m: 14.070 to 14.090 MHz, but for FT8's
  3 kHz), each signal's text live on the web page's PSK tab. Stations calling
  CQ or signing DE go to telnet port 7303 and PSK Reporter (not to RBN).
  `PSK31: "false"` turns one off. See [PSK](#psk).
- **FT8, FT4 and FT2** (off by default): decoded on the bands asked
  for by WSJT-X's FT8 and FT4 decoders and WSJT-X improved's FT2, built in
  (FT8 and FT4 the same decodes as WSJT-X's `jt9`, in 35-40% of its CPU
  at the default depth on x86-64 and half on a Pi 5, and less again with
  the faster subtraction and measured FFT plans they run with; FT2 on that
  FT4 decoder with improved's FT2 logic, in a quarter of improved's CPU
  at the default depth on x86-64, a third on a Pi 5);
  each band's latest cycle on the web page's FT8,
  FT4 and FT2 tabs; senders to PSK Reporter and, for CQs and roger reports
  in FT8 and FT4, to RBN as RBN Aggregator sends them.
- **JS8** (off by default): decoded on the bands asked for (JS8Call's dials,
  7.078 MHz on 40 m), Normal, Fast, Turbo and Slow at once, its frames put
  together into messages as JS8Call does. The web page's JS8 tab shows each
  band's activity and messages; the calls heard go to PSK Reporter with their
  grids.
- **WSPR and FST4W** (off by default): every WSPR and FST4W mode, WSPR by a
  built-in WSJT-X `wsprd` (the same decodes, about a tenth of the CPU on
  x86-64 and a sixth on a Pi 5) and FST4W by jt9's FST4W decoder, built in
  too (the same spots, about a seventh of jt9's CPU), shown on the web page's
  WSPR tab; uploaded to wsprnet.org, and to PSK Reporter.

The web page also has a **Radio** tab: a WebSDR of the receiver, on a 192 kHz
session of its own made only while a page has the tab open. Everyone with it
open sees its spectrum and waterfall; one listener at a time tunes it and
hears it (CW, USB, LSB, AM, synchronous AM, FM). Dragging the band moves it
under the dial without a break in the audio; the squelch, the meter and the
fixed gain go by the passband's noise, so they read alike on any receiver.
`RADIO: "false"` turns it off, `RADIO_PASSWORD` keeps tuning to those who know
it.

**Live CW decoding**: listening to a station in CW, on a band's spectrum or
on the Radio tab, shows what it sends as text beneath, decoded live in your
browser by a neural network the page carries (about 15 MB, fetched once).
Calls stand out and open the Lookup tab, common abbreviations show their
meaning on hover, letters the network was unsure of are faint, and the
station's speed and note are shown, with a button to tune onto it when it is
a little off. Copy takes the text, a line for each frequency. The Resources tab's Sources section says what the receiver reports of
itself, and each stream's session. Its Clock section shows the host's clock against
NTP (checked every 64 s); more than half a second off, every tab says so at
the top.

This repository holds only what an install needs: the installer, the
`docker-compose.yml` and the helper scripts. The program comes as the Docker
image [`madpsy/ubersdr_skimmer`](https://hub.docker.com/r/madpsy/ubersdr_skimmer)
(amd64 and arm64), and as one file for Linux (x86-64, 64-bit ARM), Windows
and macOS (Apple Silicon) from [Releases](https://github.com/madpsy/ubersdr_skimmer_public/releases/latest):
run that with no arguments and its web page sets it up ([the setup
wizard](#the-quickest-start-no-arguments-the-setup-wizard)).

**Status: testing.**

---

## Install

From UberSDR's Add-on Manager (`skimmer`), or on the receiver's host:

```
curl -fsSL https://raw.githubusercontent.com/madpsy/ubersdr_skimmer_public/main/install.sh | bash
```

That puts `docker-compose.yml` and the helper scripts in `~/ubersdr/skimmer`,
pulls the image and starts the container `skimmer` on UberSDR's Docker
network (`ubersdr_sdr-network`). `--force-update` (or `FORCE_UPDATE=1` when
piped) replaces an existing `docker-compose.yml`.

The Add-on Manager also adds the proxy, so the page is at
`http://<receiver>/addon/skimmer/`. By hand, in UberSDR's admin page add a
proxy with name `skimmer`, host `skimmer`, port `6101`, strip prefix on.

## Feeding UberSDR's CW spots

UberSDR takes CW spots from one CW skimmer's telnet port, set in its
`cwskimmer.yaml`. Point that at this addon and the receiver's CW spots, map,
analytics, PSKReporter uploads and the dxcluster addon's feed all come from
it:

```yaml
enabled: true
host: "skimmer"
port: 7300
```

## Configuration

Environment variables in `~/ubersdr/skimmer/docker-compose.yml`; run
`./restart.sh` after changing them. Left unset, each takes the default below.
The compose file as installed turns nearly everything on: CW, RTTY and JTTY;
FT8, FT4, FT2 (depth `deep`) and JS8 on every band skimmed; WSPR and FST4W in
every mode, `deep`; and every reporter (RBN, PSK Reporter, WSPRnet). Set a
decoder `"false"` to turn it off. If UberSDR already uploads this receiver's
CW spots to PSK Reporter, or its WSPR to WSPRnet, set `PSKREPORTER` or
`WSPRNET` to `"false"`, or each spot goes twice. (An install's compose file
is kept by `update.sh`: one made before 2026-10-16 has none of these on.)
The web page's Config tab shows the configuration the skimmer is running
with, each setting beside its variable, option and [config file](config-file.md)
key (passwords only as set or not): the receiver or radios, every stream's
centre, edges and width, what each skims and decodes, the decoders' depths
and threads, and the reporters. Its link at the foot downloads the settings
as a config file (passwords left out).

| Variable | Default | |
|---|---|---|
| `UBERSDR_URL` | `http://ubersdr:8080` | the receiver |
| `UBERSDR_PASSWORD` | | the receiver's password, if it has one |
| `BANDS` | `all` | `all` is what CW Skimmer Server skims (160–6 m, 60 m, the beacon frequencies), less what the receiver cannot tune; or a list such as `40,30,20`. `2200` and `630` (2200 m, 630 m) are never in `all` and never skimmed, CW or RTTY: named (`all,2200,630`), each gets a stream for its WSPR and FST4W and the RF tab. 10 m and 6 m have two segments each, `cw` and `beacons` (28.000–28.070 and 28.100–28.310; 50.000–50.100 and 50.400–50.500): a band alone or in `all` is both, one named that one alone, e.g. `all,10:cw` (every band, 10 m's CW segment only: a stream fewer at `iq192`). `4`, `2` and `70cm` are never in `all`: see [4 m, 2 m and 70 cm](#4-m-2-m-and-70-cm). The web page's Config tab ticks them too |
| `IQ_MODE` | `iq192` | `iq48`, `iq96`, `iq192` or `iq384`: the width of each stream |
| `MIN_MARGIN` | `15` | reduced-depth IQ, dB under the noise floor; `0` asks for lossless |
| `CALLSIGN` | the receiver's | spots go out as `CALLSIGN-#` (default: `cw_skimmer_callsign`, else the receiver's callsign) |
| `NAME`, `QTH`, `LOCATOR` | the receiver's | the station, for the telnet sign-on and RBN |
| `VALIDATION` | `normal` | `relaxed`, `normal` or `strict` |
| `SELF_SPOTTING` | `false` | `true`: spot the station's own call. By default it is never spotted, in any mode or anywhere (telnet, RBN, PSK Reporter, WSPRnet, the web page, MQTT, the feed, `WSJTX_OUT`): a station hears itself when it transmits, strongly and on its harmonics. Its own call is `CALLSIGN` and the reporters' (`RBN_CALL`, `PSKREPORTER_CALL`, `WSPRNET_CALL`), however written (`MM3NDH/P`, `EA8/MM3NDH`) |
| `BAD_CALLS` | `false` | `true`: never spot a call in `./cache/BadCalls.txt`, in any mode or anywhere (telnet, RBN, PSK Reporter, WSPRnet, the web page, MQTT, the feed, `WSJTX_OUT`), with `RBN` on or off; wildcards may be used (the form under [The bad calls file](#the-bad-calls-file)). Read again when edited; or a file's path in the container. The Reference files tab shows the calls it held |
| `RBN` | `true` | report spots to the Reverse Beacon Network (as RBN Aggregator does); `false` turns it off. RBN needs the station's locator: without one (the receiver publishes no GPS locator and `LOCATOR` is unset) the reporter does not start, the log says so, and the skimmer runs on without it |
| `RBN_DRY_RUN` | `false` | sign on to RBN and judge spots, but upload none |
| `RBN_CALL` | `CALLSIGN` | the call RBN knows the skimmer by, its spots as `RBN_CALL-#` |
| `RBN_MODES` | all | with `RBN`, the modes whose spots go to RBN, of `cw`, `rtty`, `psk31`, `psk63`, `psk125`, `ft8` and `ft4`, a comma between: `cw` sends CW alone, `rtty,ft8` only those two. The others are still skimmed and spotted everywhere else (telnet, PSK Reporter, the web page); with RTTY not sent, no RTTY skimmer signs on to RBN. The RBN tab shows which go, and counts those held back |
| `RBN_WATCH` | `false` | `true`: watch this skimmer's accuracy on RBN, on the web page's RBN Watch tab. It reads RBN's CW feed (logged in as `RBN_CALL`), which carries every skimmer's spots, and counts a spotted call as busted when few skimmers heard it there and then while a call a spelling away was heard by many, as RBN's bust lists do. It shows our busted calls (each with the call it should have been, the spot's SNR, and our speed beside the other skimmers' for the real call) and our bust rate over 15 minutes, an hour and 24 hours, beside RBN's as a whole, its median node and each skimmer software's (from RBN's node list). Each spot's verdict is final half an hour after it. Kept over a restart. The tab's Whole days part compares every node over up to 7 whole days of RBN's history, the days fetched from RBN by the skimmer (one comparison each 30 seconds; the last 7 days used kept in `./cache`): bust rates, coverage, and how closely each software's speed (WPM) readings match the other nodes' on the same signals |
| `WEB_PORT` | `6101` | the web page |
| `TELNET_PORT` | `7300` | DX-cluster telnet, in CW Skimmer Server's format, RTTY's spots on the next port (7301) in RTTY Skimmer Server's, JTTY's on 7302, every mode's on 7303; `0` turns them all off |
| `AGG_TELNET_PORT` | | with `RBN`, the reporter's local-user telnet port (as Aggregator's 7550) |
| `PSKREPORTER` | `false` | `true` reports spots to [PSK Reporter](https://pskreporter.info), as UberSDR reports its CW skimmer's: as `CALLSIGN` at `LOCATOR`, each call at most once a band in 2 minutes. JTTY's calls go too, as JTTY. If UberSDR already uploads its CW spots to PSKReporter (with `cwskimmer.yaml` pointing here), leave this off, or each spot goes twice |
| `PSKREPORTER_CALL` | `CALLSIGN` | the call reported as to PSK Reporter |
| `PSKREPORTER_ANTENNA` | | the antenna, as PSK Reporter shows it |
| `WSJTX_OUT` | | `HOST:PORT`, e.g. `192.168.1.20:2237`: the FT8, FT4, FT2, WSPR and FST4W decodes sent there as WSJT-X sends its own over UDP, for GridTracker, JTAlert and the like (see [Decodes to WSJT-X programs](#decodes-to-wsjt-x-programs)). Give the address of the PC the program runs on. Unset: off |
| `WSJTX_OUT_ID` | `UberSDR Skimmer` | the instance's Id, as those programs show it |
| `MQTT_UBERSDR` | `true` | publish the skimmer's health and, with `RBN_WATCH`, RBN Watch's live bust figures to MQTT through UberSDR's own MQTT connection (its addon ingest port, port 6926 on the sdr-network): nothing to set here or in UberSDR, and with Home Assistant discovery on in UberSDR they appear there as entities of an "UberSDR CALL Skimmer" device. Never spots: UberSDR publishes the skimmer's spots itself (from [the feed](#the-feed-every-spot-and-the-skimmers-health-for-your-own-program)). Dormant while the receiver's MQTT is off. `false` turns it off; a URL names the port elsewhere. Unset is `true`, so an install from before this setting has it too. See [MQTT](#mqtt) |
| `MQTT` | | `mqtt://HOST[:PORT]` or `mqtts://HOST[:PORT]` (TLS): also publish straight to your own broker, every spot of every mode as well as the figures ([MQTT](#mqtt)). Unset: off |
| `MQTT_USER`, `MQTT_PASSWORD` | | that broker's login |
| `MQTT_TOPIC` | `ubersdr-skimmer/CALLSIGN` | the topics' prefix there |
| `MQTT_HA` | `false` | `true` (or a discovery prefix, default `homeassistant`): Home Assistant MQTT discovery on that broker |
| `MQTT_INSECURE` | `false` | `true`: the broker's TLS certificate is not checked (one of its own making) |
| `QRZ_USER`, `QRZ_PASSWORD` | | a [QRZ.com](https://www.qrz.com) login with an XML Data subscription: each call spotted is looked up (10,000 kept, the least recently spotted forgotten first), placing it on the web page's Map tab and giving its grid square to PSK Reporter. Checked at startup: if QRZ refuses it, the log and the Map tab say so and the skimmer runs on without. Not needed as an addon: the calls are asked of UberSDR's own lookups (its `lookup_services`, with `skimmer` among its `trusted_containers`), these used only if UberSDR serves none. Commented out in the compose file: uncomment and set them |
| `QRZ_VALIDATE` | `false` | `true`, with QRZ lookups (UberSDR's, or `QRZ_USER` and `QRZ_PASSWORD`): spot only calls QRZ knows. A call QRZ does not know is not spotted (and asked again after a day); a spot waits up to 10 s for QRZ's answer. When QRZ cannot answer (down, an error, too slow) the spot goes out as without it, and the call is asked again at its next spot. Beacons are not checked |
| `AUTO_CALIBRATE` | `false` | `true`: with `RBN`, calibrate the frequency by SM7IUN's skew as each day's list comes in ([Frequency calibration for each radio](#frequency-calibration-for-each-radio): its rules) |
| `FREQ_CALIBRATION` | `1` | how far the radio reads high: every frequency is divided by it, as by CW Skimmer Server's `FreqCalibration`: a factor (`1.000000468`) or ppm (`+0.5ppm`). [SM7IUN](https://sm7iun.se/rbn/analytics/) measures each RBN skimmer's error daily; the web page's RBN tab shows this skimmer's and the factor to set. A change shows fully in SM7IUN's list from the second day after it. With radios in `EXTRA_ARGS`, this is the default; a `--freq-calibration` after a radio there is that radio's ([Frequency calibration for each radio](#frequency-calibration-for-each-radio)) |
| `CW` | `true` | skim CW and spot its calls: telnet port 7300, RBN and PSK Reporter. `false` skims none, leaving RTTY, JTTY, FT, WSPR and JS8 running; a list of bands, e.g. `40,20`, skims CW on those alone, each one among `BANDS`, the other bands' streams running for the rest |
| `CW_NN` | `on` | the CW neural network: each CW signal is read again by a small network built into the program, beside the decoder, so weak, fading and hand-keyed stations are spotted more often, for about a thousandth of a core a signal. `off` reads with the decoder alone |
| `CW_SEGMENTS` | the skimmer's | CW segments of your own, band by band, in kHz: `160:1800-2000,40:7000-7125,10:cw:28000-28100` (10 and 6 m name the segment, `cw` or `beacons`). The bands not named keep the skimmer's. Anywhere within the band's edges, at least 1 kHz; the digital windows inside stay unskimmed. Wider can take more of the receiver's streams, which the log says at start. With `CONFIG`, edit them on the web page's Config tab instead (CW segments) |
| `NOISE_FILTER` | `true` | keep tracks off SSB, data, noise and swept carriers in the CW segments (shown tinted on the web page); `false` tracks them as any signal |
| `GAP_FILL` | `true` | silence where the UberSDR's packets went missing (found by their timestamps), so WSPR and FT keep time; `false` passes the stream as it comes |
| `RTTY_FILTER` | `true` | find RTTY (two-tone FSK at the usual shifts) anywhere in the band but the digital modes' windows and keep tracks off it and its sidebands, which CW decoders otherwise read callsigns out of (shown tinted on the web page, with its shift). `false` tracks it as any signal, and decodes no RTTY |
| `RTTY` | `true` | decode the RTTY found (45.45 baud, 170 Hz; the web page's RTTY tab) and spot its calls by CW's rules: on telnet port 7301, to RBN as RTTY and, with `PSKREPORTER`, to PSK Reporter as RTTY. `false` decodes and spots none; the filter still keeps CW tracks off it. A list of bands, e.g. `20,15`, decodes it on those alone, each one among `BANDS` |
| `RTTY_SEGMENTS` | the skimmer's | where RTTY is spotted, band by band, in kHz: `20:14080-14100,40:7040-7100`. The bands not named keep the skimmer's, the whole band. Anywhere within the band's edges, at least 1 kHz; never in the digital windows inside. RTTY outside is still decoded (the RTTY tab), not spotted. The CW segments place the streams: what of a range none holds the log says at start. With `CONFIG`, edit them on the web page's Config tab instead (RTTY segments) |
| `MAX_RTTY` | `100` | RTTY signals each band decodes at once, shared by its streams (10 m has several); past it a new one goes undecoded (still kept clear of CW tracks), the log says so and the web page's RTTY bar shows it full |
| `RTTY_TENS_HZ` | `false` | `true`: RTTY spots' frequencies to 10 Hz (`14083.45`), as RTTY Skimmer Server's `TensHz=1`, on telnet ports 7301 and 7303 and to RBN, which keeps the second decimal; `false` to 100 Hz (`14083.5`), as RTTY Skimmer Server's by default. CW's are always 100 Hz |
| `JTTY` | `true` | decode WSJT-X 3.2's JTTY on its dials (7.090, 14.090, 21.090 and 28.090 MHz) wherever a stream covers one, shown live on the web page's JTTY tab; streams take a dial in where that costs no more of them. Its calls go to telnet port 7302 and PSK Reporter (with `PSKREPORTER`), never to RBN. `false` decodes none; a list of bands, e.g. `40,20,15`, decodes it on those dials only |
| `PSK31`, `PSK63`, `PSK125`, `QPSK31` | on | each PSK mode on its own: on by default on every band of `BANDS` whose streams reach a PSK segment already; `true` places streams for it on every band with one, a list of bands, e.g. `40,20`, on those alone; `false` turns it off. Shown live on the web page's PSK tab; stations calling CQ or signing DE go to telnet port 7303 (every mode's; PSK has no port of its own) and, with `PSKREPORTER`, to PSK Reporter; PSK31's, PSK63's and PSK125's CQs also go to RBN, with `RBN` on (`RBN_MODES`). PSK31 and PSK63 are the usual two |
| `PSK_SEGMENTS` | the skimmer's | where PSK is looked for, band by band, in kHz, in place of the skimmer's: `20:14070-14080,40:7040-7044,40:7070-7074`. A band may have several; one not named keeps the skimmer's (the table under [PSK](#psk)). Anywhere within the band's edges, at least 1 kHz each. A band's streams take them in; what of one none can hold the log says at start. With `CONFIG`, edit them on the web page's Config tab instead (PSK segments) |
| `MAX_PSK` | `50` | PSK signals each band decodes at once, shared by its streams; past it a new one goes undecoded, and the log says so |
| `FT8`, `FT4`, `FT2` | | bands to decode each mode on, e.g. `20,40` or `all`, or `true` for every band of `BANDS` with the mode's dial (default none), with WSJT-X's FT8 and FT4 decoders and WSJT-X improved's FT2, built in: senders to PSK Reporter (with `PSKREPORTER`) and FT8's and FT4's CQs to RBN; each mode's tab on the web page. Each band must be among `BANDS` |
| `FT8_DEPTH`, `FT4_DEPTH`, `FT2_DEPTH` | `normal` (the compose file: `deep`) | the decoding depth: `fast`, `normal` or `deep` |
| `FT8_THREADS`, `FT4_THREADS`, `FT2_THREADS` | every dial at once (the compose file: `4`) | the mode's decodes at once, every dial's together: a cycle waits its turn, dropped if not decoded within two cycles; the built-in decoders only |
| `MSK144` | | `true` for 6 m when it is in `BANDS`, `6`, or `false` (default none): MSK144, meteor scatter, on 6 m's dials (50.260 and 50.380 MHz), WSJT-X's decoder built in; to PSK Reporter (with `PSKREPORTER`), never RBN; the web page's MSK144 tab. Needs a receiver that reaches 50 MHz |
| `MSK144_DEPTH` | `deep` | `fast` (single pings only), `normal` or `deep` (also averages over frames) |
| `MSK144_THREADS` | every dial at once | as `FT8_THREADS`, for MSK144 |
| `FT8_NN` | `on` | a neural soft demodulator (built in: nothing to install), tried on each FT8 candidate WSJT-X's own metrics fail, implausible OSD and a-priori decodes dropped: about 9% more FT8 decodes for about 1.7x FT8's CPU; `off` without it, or an `.onnx` model's path; built-in decoder only |
| `FT8_NN_LEVEL` | `1` | with `FT8_NN`: `2` tries harder on each candidate, about 1% more decodes for about 2.4x FT8's CPU |
| `FT8_JT9` | `false` | `true`: FT8 by the `jt9` program (`JT9`) instead of the built-in decoder |
| `FT4_JT9` | `false` | `true`: FT4 by the `jt9` program (`JT9`) instead of the built-in decoder |
| `FT2_JT9` | `false` | `true`: FT2 by the `jt9` program (`JT9`, WSJT-X improved's) instead of the built-in decoder |
| `JT9` | `/usr/bin/jt9` | the jt9 program for `FT8_JT9`, `FT4_JT9`, `FT2_JT9` and `FST4W_JT9` (the image has none: mount one in, e.g. WSJT-X improved's for FT2) |
| `JS8` | | bands to decode JS8 on, e.g. `20,40` or `all`, or `true` for every band of `BANDS` with a JS8 dial (default none): Normal, Fast, Turbo and Slow, the calls heard to PSK Reporter (with `PSKREPORTER`) with their grids, never RBN; the web page's JS8 tab. Each band must be among `BANDS`. Needs nothing in the container |
| `WSPR` | | bands to decode WSPR and FST4W on, e.g. `20,40,80eu` or `all` (every dial but 22 and 8 m's: those by name, with a stream's centre in `BANDS`, e.g. `13.5551`), or `true` for every band of `BANDS` with a WSPR dial (default none; `80` is both 80 m dials when the stream holds 80eu, `60` likewise), with WSJT-X's `wsprd` and jt9's FST4W decoder, built in; the web page's WSPR tab. |
| `WSPR_MODES` | `W2,F2,F5`, and `W2,F2,F5,F15,F30` on 2200 m and 630 m | `W2` (WSPR), `W15` (WSPR-15), `F2`, `F5`, `F15`, `F30` (FST4W-120 to -1800) or `all`; a band's own after a space, e.g. `W2,F2,F5 2200:F15,F30 630:all`: a band named takes its own, the list without a band every other (2200 m and 630 m too). Each band keeps only the slice of audio the decoders read, about 11 MB a band with all |
| `WSPR_DEPTH` | `deep` | `fast`, `normal` or `deep` (wsprd `-qB`, `-C 500 -o 4`, `-C 500 -o 4 -d`) |
| `WSPR_NOISE_CAL` | | each band's noise is measured every 2 minutes in dBFS/Hz; dB added to make it dBm/Hz, measured for your receiver: one for every band (`-130`) or a band's own (`-130 20:-128.5`) |
| `WSPR_THREADS` | `4` | WSPR decoders run at once (half the cores if fewer: 2 on a Pi 5); a band and mode one at a time |
| `FST4W_THREADS` | `4` | FST4W decoders run at once, a pool apart from WSPR's (half the cores if fewer); a band and mode one at a time (a band's FST4W modes one at a time), FST4W-1800 one at a time (about 0.5 GB) |
| `WSPRD` | | a wsprd program to decode WSPR with instead of the built-in one (the same decodes), mounted in (the image has none) |
| `WSPRD_ARGS` | | wsprd's flags in place of `WSPR_DEPTH`'s, e.g. `-C 500 -o 3 -d`; not `-a`, `-c`, `-0`, `-f`, `-m` or a file |
| `FST4W_JT9` | `false` | `true`: FST4W by the `jt9` program (`JT9`) instead of the built-in decoder |
| `FST4W_SPREAD` | `fast` | the built-in FST4W decoder's spread: `fast` (within 0.0001 Hz of jt9's), `exact` (jt9's) or `off` |
| `WSPRNET` | `false` | `true` uploads WSPR and FST4W spots to [wsprnet.org](https://wsprnet.org) as `CALLSIGN` at `LOCATOR`; spots wait in `/dev/shm` until wsprnet takes them. If UberSDR already uploads this receiver's WSPR, leave this off. The WSPRnet tab also shows [wspr.live](https://wspr.live)'s ranking of every reporter (yesterday, the last 24 hours, today), fetched a minute after start and hourly |
| `WSPRNET_CALL` | `CALLSIGN` | the call uploaded as to wsprnet |
| `STATIC_FILTER` | `full` | static crashes (lightning far off, lifting the whole band for a few ms several times a second): `full` starts no track, and keeps none running, on a signal over the threshold only because a crash lifted the band; `starts` starts none so but lets crashes keep running tracks; `off` tracks them as any signal. The web page shows how often they come (the noise floor drawn bolder, and the stream's "static" figure) |
| `RADIO` | `true` | the web page's Radio tab: a 192 kHz session of its own on the receiver, opened while a page has the tab open and closed 10 s after the last leaves. `false` turns it off |
| `RADIO_PASSWORD` | | the Radio tab tuned only by a page that gives this; anyone may still watch its spectrum. Unset: anyone may tune it |
| `FETCH` | `true` | download the latest reference files (cty.dat, MASTER.SCP, the cluster's calls, RBN's bcn.csv and patt3ch.lst) at start and as they are due. `false`: never; the copies built into the program are used (or your own, below), never one a run before downloaded |
| `CTY_FILE`, `SCP_FILE`, `CALLS_FILE`, `BCN_FILE`, `PATT3CH_FILE`, `RTTY_CONTESTS_FILE` | | your own cty.dat, MASTER.SCP, cluster-cw-calls.txt, bcn.csv, patt3ch.lst or rtty-contests.txt instead of the fetched or built-in one: `true` for the file of that name in `./cache` (`~/ubersdr/skimmer/cache/patt3ch.lst`), or a path in the container. Used always and never fetched over; the Reference files tab says which copy is in use |
| `EXTRA_ARGS` | | any other option (all of them under [Every option](#every-option)) |
| `CONFIG` | | a [config file](#a-config-file-instead) to take every setting from instead, e.g. `/data/config/ubersdr-skimmer/config.json`; the variables above are then unused |
| `SDRPLAY` | | skim an SDRplay RSP plugged into the host instead of the receiver: its serial number, or `any` (the only one): see [An SDRplay RSP in Docker](#an-sdrplay-rsp-in-docker). `UBERSDR_URL`, `UBERSDR_PASSWORD`, `IQ_MODE`, `MIN_MARGIN` and `GAP_FILL` are then unused; `BANDS` must lie in one window of the RSP (e.g. `30,20`, `17,15`, `80,60,40`; unset or `all`, `30,20`; with `SDRPLAY_TUNER` `both`, one band, `40`). Set `CALLSIGN` and `LOCATOR`: there is no receiver to take them from |
| `SDRPLAY_TUNER` | `1` | an RSPduo's tuner: `1`, `2`, or `both` (its two tuners as two radios, one band each: `BANDS` tuner 1's, `SDRPLAY_BANDS2` tuner 2's) |
| `SDRPLAY_BANDS2` | | with `SDRPLAY_TUNER` `both`, tuner 2's band |
| `SDRPLAY_ANTENNA` | `A` | the RSP's input: `A`, `B`, `C` or `hiz`, as the model has them (an RSPduo's `hiz` is tuner 1's) |
| `SDRPLAY_GAIN` | `agc` | `agc`, `agc:LNA` (the AGC, the LNA no lower than that state), or `GR:LNA` fixed (IF gain reduction 20–59 dB, LNA state) |
| `SDRPLAY_NOTCHES` | `true` | `false`: the RSP's FM and DAB notch filters off |
| `AIRSPYHF` | | skim an Airspy HF+ plugged into the host instead of the receiver: its serial number (16 hex digits), or `any` (the only one): see [An Airspy HF+ in Docker](#an-airspy-hf-in-docker). `UBERSDR_URL`, `UBERSDR_PASSWORD`, `IQ_MODE`, `MIN_MARGIN` and `GAP_FILL` are then unused; `BANDS` is its one band (unset or `all`, `20`). Set `CALLSIGN` and `LOCATOR`: there is no receiver to take them from |
| `AIRSPYHF_GAIN` | `agc` | `agc`, `agc:low` (its AGC at its low threshold), or `ATT` fixed (its attenuator, 0–48 dB in 6 dB steps, AGC off); each `+preamp` for its preamp (e.g. `agc+preamp`) |
| `AIRSPY` | | skim an Airspy R2 or Mini plugged into the host instead of the receiver: its serial number (16 hex digits), or `any` (the only one): see [An Airspy R2 or Mini in Docker](#an-airspy-r2-or-mini-in-docker). `UBERSDR_URL`, `UBERSDR_PASSWORD`, `IQ_MODE`, `MIN_MARGIN` and `GAP_FILL` are then unused; `BANDS` is its one band, 12 m or above (unset or `all`, `10`). Set `CALLSIGN` and `LOCATOR`: there is no receiver to take them from |
| `AIRSPY_GAIN` | `agc` | `agc` (the skimmer's AGC), or one of its gain steps fixed, 0–21; each `+linearity`, `+sensitivity` or neither |
| `AIRSPY_BIAS_TEE` | `false` | `true`: 4.5 V on its antenna input, for an active antenna |
| `RTLSDR` | | skim an RTL-SDR dongle plugged into the host instead of the receiver: its serial number, or `any` (the only one): see [An RTL-SDR in Docker](#an-rtl-sdr-in-docker). `UBERSDR_URL`, `UBERSDR_PASSWORD`, `IQ_MODE`, `MIN_MARGIN` and `GAP_FILL` are then unused; `BANDS` is its one band (unset or `all`, `20`). Set `CALLSIGN` and `LOCATOR`: there is no receiver to take them from |
| `RTLSDR_GAIN` | `agc` | `agc` (the skimmer's AGC), or the tuner's gain fixed, 0–50 dB |
| `RTLSDR_BIAS_TEE` | `false` | `true`: 4.5 V on its antenna input, for an active antenna (RTL-SDR Blog V3, V4) |
| `RX888` | | skim an RX888 MkII plugged into the host instead of the receiver: its serial number, or `any` (the only one): see [An RX888 in Docker](#an-rx888-in-docker). `UBERSDR_URL`, `UBERSDR_PASSWORD`, `IQ_MODE`, `MIN_MARGIN` and `GAP_FILL` are then unused; `BANDS` is every band of its one stream (unset or `all`: 160–10 m, and 6 m at 129.6 MS/s). Set `CALLSIGN` and `LOCATOR`: there is no receiver to take them from |
| `RX888_RATE` | `64.8` | MS/s: `64.8` (to 30.4 MHz) or `129.6` (to 60.9 MHz, with 6 m: twice the USB and CPU) |
| `RX888_GAIN` | `agc` | `agc` (its AGC), or the VGA's gain fixed, −25 to 34 dB |
| `RX888_ATTENUATION` | `0` | its attenuator, 0–31.5 dB |
| `RX888_BIAS_TEE` | `false` | `true`: power on its HF input, for an active antenna |
| `PERSEUS` | | skim a Microtelecom Perseus plugged into the host instead of the receiver: its number (`1234`), or `any` (the only one): see [A Perseus in Docker](#a-perseus-in-docker). `UBERSDR_URL`, `UBERSDR_PASSWORD`, `IQ_MODE`, `MIN_MARGIN` and `GAP_FILL` are then unused; `BANDS` is its one band (unset or `all`, `20`). Set `CALLSIGN` and `LOCATOR`: there is no receiver to take them from |
| `PERSEUS_GAIN` | `agc` | `agc` (the skimmer's AGC), or its attenuator fixed: `0`, `10`, `20` or `30` dB; each `+preamp` for its preamp (e.g. `agc+preamp`) |
| `PERSEUS_RATE` | `auto` | `auto`, or `125`, `250`, `500`, `1000`, `1600` or `2000` kS/s |
| `PERSEUS_DITHER` | `false` | `true`: the ADC's dither on |
| `PERSEUS_WIDEBAND` | `false` | `true`: its preselector bypassed |

Each band is its own session on the receiver. UberSDR's usual configuration
lets addons on its Docker network past the session limits; if yours does not,
set `UBERSDR_PASSWORD` to its bypass password.

The fetched reference lists (cty.dat, MASTER.SCP and RBN's), FFTW's wisdom and
the RBN reporter's state are kept in `~/ubersdr/skimmer/cache`. Every
reference list is also built into the program (the latest there was when it
was built), so it has them before, or without, any download; the web page's
Reference files and Config tabs say which copy is in use for each: fetched
online, built in or a local file.

### Your own CW segments

The skimmer skims CW where CW Skimmer Server does (the table under
`BANDS`, and the Config tab's CW segments). To skim more of a band, or
less, give that band a range of your own in kHz; every other band keeps
the built-in one:

```yaml
      CW_SEGMENTS: "160:1800-2000,40:7000-7125,10:cw:28000-28100"
```

That is all of 160 m for a contest, 40 m up to 7.125 for the US CW
sub-band, and 10 m's CW segment run up to its beacon segment, so 10 m has
no gap at 28.070-28.100. 10 m and 6 m have two segments each, so name the
one you mean: `10:cw`, `10:beacons`, `6:cw` or `6:beacons`. Several entries
are separated by commas.

A range can go anywhere inside the band's edges (any IARU region's widest),
band plan or not, and must be at least 1 kHz wide. 10 m's and 6 m's two
segments may touch but not overlap. The FT8, FT4, FT2, JS8 and WSPR windows
inside a range are still left out (`EXTRA_ARGS: "--skim-digital"` skims them too). A slip is
refused at start, with what was probably meant: MHz or Hz in place of kHz
(`14.0-14.1`), the ends the wrong way round, or a range in another band than
the one named. The container then stops, and `docker logs skimmer` says why.

A wider range can take more of the receiver's sessions: 160 m at
1800-2000 takes three streams at `iq96`, where the built-in 1800-1890 takes
one. The log says so at start, and says if any part of a range is in no
stream at all. The Config tab's CW segments shows each band's built-in and
running range, how much of it is skimmed less the digital windows, and how
many streams hold it.

With a config file (`CONFIG`), the segments are `cw.segments_khz` in it, and
the Config tab's CW segments edits them behind the admin password: type over
a band's range, or Reset it to the built-in one (which takes it out of the
file, so it follows the built-in table as later versions change it). Saving
checks the file as a start would, saying what the log would, and restarts
the skimmer. An install made before this has no `CW_SEGMENTS` line in its
`docker-compose.yml` (`update.sh` keeps the file as it is): add the line
under `CW:` yourself.

### Your own RTTY segments

RTTY is spotted anywhere in a band but its digital windows. To spot it
only where you want it, say in the RTTY sub-bands, give a band a range of
your own in kHz; every other band keeps the whole band:

```yaml
      RTTY_SEGMENTS: "20:14080-14100,40:7040-7100"
```

They are given as CW segments are (above), one range a band, and refused
for the same slips. RTTY outside a range is still decoded and shown on the
web page's RTTY tab, its call marked as not spotted there; only the spots,
and the RTTY ranges RBN is told, keep to the segments. The CW segments
place the streams, never these, so a range reaching past what the streams
hold is heard only in part: the log says so at start, and the Config tab's
RTTY segments shows what each band's streams hold.

With a config file (`CONFIG`), the segments are `rtty.segments_khz` in it,
edited on the Config tab's RTTY segments behind the admin password, each
with a Reset to the built-in whole band. An install made before this has no
`RTTY_SEGMENTS` line in its `docker-compose.yml`: add the line under
`RTTY:` yourself.

### PSK

PSK31, PSK63, PSK125 and QPSK31 are all on by default, on every band of
`BANDS` whose stream reaches a PSK segment already: no stream is opened or
made wider for them. Each is set by itself:

```yaml
      PSK31: "true"       # every band with a PSK segment, more streams if need be
      PSK63: "40,20"      # these bands alone, the same
      QPSK31: "false"     # off
```

They are looked for where PSK is worked and over the whole of what its
contests allow, less FT8's own 3 kHz, which costs little CPU:

| Band | kHz | Band | kHz |
|---|---|---|---|
| 160 | 1838-1843 | 17 | 18100-18109 |
| 80 | 3580-3615 | 15 | 21070-21074 and 21077-21148 |
| 40 | 7040-7074 and 7077-7125 | 12 | 24920-24929 |
| 30 | 10140-10150 | 10 | 28070-28074 and 28077-28189 |
| 20 | 14070-14074 and 14077-14125 | 6 | 50290-50300 |

`PSK_SEGMENTS` has your own in place of a band's, as many as you like:

```yaml
      PSK_SEGMENTS: "20:14070-14080,40:7040-7044"
```

FT8's own 3 kHz on 20, 15 and 10 m is left out: nobody works PSK there, and
it costs the most to look through. A band named has only what is given for it, so name both of
40 m's to keep both. A band the skimmer has none for (60 m) is decoded once
given one. Wider costs more: every signal in a segment, FT8's too, is looked
at to see whether it is PSK. A band's streams take its segments in; the log
says at start what of one none of them can hold.

Nothing is shown, spotted or counted until what is read is text. Each signal
has a pane on the web page's PSK tab, with its mode, its text, its SNR (in
2500 Hz) and a speaker to listen. A station is spotted as RTTY's are, read
over by over: CQ when it calls, DE when it signs; one only named by another
is not. Characters the decoder is not sure of go to the spotter as `?`, so no
call is made of them.

An install made before this has none of these lines in its
`docker-compose.yml`: add them under `environment:` by hand.

### An SDRplay RSP in Docker

The image carries the SDRplay API ([OpenRSP](https://openrsp.dev)'s, a
drop-in for SDRplay's) and starts its service itself. Three things on the
host, once:

1. The RSP's udev rule, so the container (which does not run as root) may
   open it: `/etc/udev/rules.d/66-sdrplay.rules` with
   `SUBSYSTEM=="usb", ATTR{idVendor}=="1df7", MODE:="0666"`, then
   `sudo udevadm control --reload-rules`, and unplug the RSP and plug it in
   again. (SDRplay's API or OpenRSP installed on the host puts it there; then
   stop the host's own service, `sudo systemctl disable --now sdrplay`: one
   service at a time may have the RSP.)
2. In `docker-compose.yml`, uncomment the two USB lines: `- /dev/bus/usb:/dev/bus/usb`
   under `volumes`, and `device_cgroup_rules: ["c 189:* rmw"]` (the RSP comes
   back as a new USB device once its firmware is loaded).
3. `SDRPLAY: "any"` (or its serial number) and `BANDS` within one window of
   it, e.g. `"30,20"`, then `./restart.sh`.

`docker exec skimmer ubersdr-skimmer --sdrplay-check` says what is missing,
layer by layer, and streams from each RSP for a moment.

### An Airspy HF+ in Docker

The skimmer has Airspy's library built in: nothing to install in the image.
Three things on the host, once:

1. The HF+'s udev rule, so the container (which does not run as root) may
   open it: `/etc/udev/rules.d/52-airspyhf.rules` with
   `SUBSYSTEM=="usb", ATTR{idVendor}=="03eb", ATTR{idProduct}=="800c", MODE:="0666"`,
   then `sudo udevadm control --reload-rules`, and unplug the HF+ and plug it
   in again. (Airspy's own rule gives it to the `plugdev` group only; `:=`
   keeps a distribution's `libairspyhf` package's rule from setting it back.)
2. In `docker-compose.yml`, uncomment the two USB lines, as for an RSP.
3. `AIRSPYHF: "any"` (or its serial number) and `BANDS` its one band, e.g.
   `"20"`, then `./restart.sh`.

`docker exec skimmer ubersdr-skimmer --airspyhf-check` says what is missing,
layer by layer, and streams from each HF+ for a moment.

### An Airspy R2 or Mini in Docker

The skimmer has Airspy's library built in: nothing to install in the image.
Three things on the host, once:

1. Its udev rule, so the container (which does not run as root) may open it:
   `/etc/udev/rules.d/52-airspy.rules` with
   `SUBSYSTEM=="usb", ATTR{idVendor}=="1d50", ATTR{idProduct}=="60a1", MODE:="0666"`,
   then `sudo udevadm control --reload-rules`, and unplug it and plug it in
   again. (A distribution's own rule gives it to the `plugdev` group only.)
2. In `docker-compose.yml`, uncomment the two USB lines, as for an RSP.
3. `AIRSPY: "any"` (or its serial number) and `BANDS` its one band, e.g.
   `"2"`, then `./restart.sh`.

`docker exec skimmer ubersdr-skimmer --airspy-check` says what is missing,
layer by layer, and streams from each one for a moment.

### An RTL-SDR in Docker

The skimmer has the RTL-SDR Blog driver built in: nothing to install in the
image. Three things on the host, once:

1. Keep the kernel's TV driver off it, and let the container (which does not
   run as root) open it: `/etc/modprobe.d/blacklist-rtlsdr.conf` with
   `blacklist dvb_usb_rtl28xxu`, and `/etc/udev/rules.d/52-rtlsdr.rules`
   with
   `SUBSYSTEM=="usb", ATTRS{idVendor}=="0bda", ATTRS{idProduct}=="2838", MODE:="0666"`
   (and the same line with `2832`; `:=` keeps a distribution's `librtlsdr`
   package's rule from setting it back), then `sudo rmmod dvb_usb_rtl28xxu`,
   `sudo udevadm control --reload-rules`, and unplug the dongle and plug it
   in again.
2. In `docker-compose.yml`, uncomment the two USB lines, as for an RSP.
3. `RTLSDR: "any"` (or its serial number) and `BANDS` its one band, e.g.
   `"20"`, then `./restart.sh`.

`docker exec skimmer ubersdr-skimmer --rtlsdr-check` says what is missing,
layer by layer, and streams from each dongle for a moment.

### An RX888 in Docker

The skimmer has the RX888's driver and firmware built in: nothing to install
in the image. Two things on the host, once:

1. Let the container (which does not run as root) open it:
   `/etc/udev/rules.d/52-rx888.rules` with
   `SUBSYSTEM=="usb", ATTRS{idVendor}=="04b4", ATTRS{idProduct}=="00f3", MODE:="0666"`
   and the same line with `00f1` (its two USB identities: in its bootloader,
   and with its firmware running), then `sudo udevadm control --reload-rules`,
   and unplug it and plug it in again.
2. In `docker-compose.yml`, uncomment the two USB lines, as for an RSP (it
   comes back as a new USB device once its firmware is loaded, which the
   `device_cgroup_rules` line allows).

Then `RX888: "any"` (or its serial number), `BANDS` as it is (`all`), and
`./restart.sh`. A Raspberry Pi 5 keeps up with 64.8 MS/s (the default); 129.6
takes about one and a half of its cores for the RX888 alone.

`docker exec skimmer ubersdr-skimmer --rx888-check` says what is missing,
layer by layer, and streams from it for a moment.

### A Perseus in Docker

The skimmer has the Perseus's driver, firmware and FPGA configurations built
in: nothing to install in the image. Two things on the host, once:

1. Let the container (which does not run as root) open it:
   `/etc/udev/rules.d/52-perseus.rules` with
   `SUBSYSTEM=="usb", ATTRS{idVendor}=="04b4", ATTRS{idProduct}=="325c", MODE:="0666"`,
   then `sudo udevadm control --reload-rules`, and unplug it and plug it in
   again.
2. In `docker-compose.yml`, uncomment the two USB lines, as for an RSP (it
   comes back as a new USB device once its firmware is loaded, which the
   `device_cgroup_rules` line allows).

Then `PERSEUS: "any"` (or its number) and `BANDS` its one band, e.g. `"20"`,
and `./restart.sh`.

`docker exec skimmer ubersdr-skimmer --perseus-check` says what is missing,
layer by layer, and streams from each Perseus for a moment.

### Spots and charts kept over a restart

The spots of the last 24 hours (the Analytics, Map, Lookup, NCDXF and Beacons
tabs) are saved beside the config file and put back at the next start:
`config-spots.bin` beside `config.json` (a `--config FILE` run's
`FILE-spots.bin`), or `spots.bin` in the same directory when started with
options. Saved every 5 minutes, only the spots new since the last save (24
bytes each), and in full when the program stops. A disk that is full,
read-only or slow costs the saved spots and nothing else, and a file that is
broken is read as far as it is whole, else started afresh. Beside it, each
saved whole: the Analytics tab's WSPR noise (`spots-wspr-noise.bin`) and
decoders over time (`spots-decoders.bin`) and, with `RBN_WATCH`, the RBN
Watch tab's figures (`spots-rbn-watch.bin`, compressed) every 5 minutes, and the RF tab's
day (`spots-rf.bin`, some 350 kB a stream) every 30 minutes, all when the
program stops; a stream's RF record is put back only if the stream covers
the same frequencies. In Docker they are in `/data/config`, the compose
file's `./config` volume, so they are kept over an update too.

### A config file instead

Every setting can be in one JSON file instead of these variables or a command
line: [config-file.md](config-file.md) has its rules, every key and examples.
In the compose file, uncomment `CONFIG`; the file is then (in the
`./config:/data/config` volume) `~/ubersdr/skimmer/config/ubersdr-skimmer/config.json`.
The program run yourself reads `~/.config/ubersdr-skimmer/config.json`
(Windows: `%APPDATA%\ubersdr-skimmer\config.json`) when started with no
arguments (with none there, its web page on port 9101 is a [setup
wizard](#the-quickest-start-no-arguments-the-setup-wizard) that writes the
file and starts from it), or `--config FILE`. A skimmer run from a file can
then be edited on its Config tab, behind that password. The addon and the
compose file never show the wizard. To turn a command line that works into a file:

```
ubersdr-skimmer --write-config config.json --url http://ubersdr:8080 --bands all --rbn
```

### The bad calls file

`BadCalls.txt` (with `BAD_CALLS: "true"`, `~/ubersdr/skimmer/cache/BadCalls.txt`)
lists calls that are never spotted, in any mode or anywhere: telnet, RBN,
PSK Reporter, WSPRnet, the web page's spots, MQTT, the feed and
`WSJTX_OUT`, whether `RBN` is on or not. (Text and decodes are still shown
as they are read.) It is a plain text file, one callsign a line:

```
# busted calls the skimmer keeps hearing
T2X
E5ABC
DL1ABC/P
# with wildcards
DL1ABC*
T2?
*/QRP
```

- A line is a whole call: `DL1ABC` holds `DL1ABC` only, not `DL1ABC/P`.
- `*` stands for any characters, or none, and `?` for any one: `DL1ABC*`
  holds `DL1ABC`, `DL1ABC/P` and `DL1ABCD`; `T2?` holds `T2X` but not `T2XY`.
  Mind how much a short one holds: `G*` is every call starting with G. A
  line of wildcards alone (`*`) is refused.
- Upper or lower case alike; spaces around the call are ignored.
- Blank lines and lines starting with `#` are skipped.
- Only the spotted call is checked, and a beacon in the list is held too.
- It is checked line by line, as the reference files below are: a line
  that is not a callsign (two calls on one line, text pasted in) is
  refused, saying which line. Saved changes are read within a few seconds,
  no restart needed; a change that does not read keeps the list in use, and
  the Resources tab shows why. A file not there yet holds no calls until it
  is (and is read when it appears).
- Or upload it on the Resources tab, as the admin: it is checked, said
  taken ("12 bad calls") or refused with why, and held at once. With
  `BAD_CALLS: "true"` it replaces `./cache/BadCalls.txt`; without it,
  it is kept in `./cache/ubersdr-skimmer/own/` and held at every start.
- The Reference files tab shows how many spots it held since the start, and
  the calls held most.

### Your own reference files

The skimmer uses six reference files: cty.dat (countries), MASTER.SCP
(known calls), cluster-cw-calls.txt (calls heard on the cluster),
bcn.csv (RBN's beacons), patt3ch.lst (the call shapes RBN takes) and
rtty-contests.txt (what RTTY contest stations send); and there is your
BadCalls.txt ([above](#the-bad-calls-file)), which is held to the same
rules below, saved and uploaded the same way. Normally they are
downloaded as they are updated, or the copies built into the program are
used. Any of them can be your own instead, in either of two ways:

- **Name it.** In `docker-compose.yml`, `CTY_FILE`, `SCP_FILE`,
  `CALLS_FILE`, `BCN_FILE`, `PATT3CH_FILE` or `RTTY_CONTESTS_FILE`:
  `"true"` for the file of that name in `./cache` (for example
  `PATT3CH_FILE: "true"` and your file at
  `~/ubersdr/skimmer/cache/patt3ch.lst`), or a path inside the container.
  Running the program yourself, `--cty`, `--scp`, `--calls`, `--bcn`,
  `--patt3ch` or `--rtty-contests` (in a config file `data.cty`,
  `data.scp`, `data.calls`, `data.bcn`, `data.patt3ch`, `rtty.contests`).
- **Upload it** on the web page's Resources tab, as the admin (an admin
  password set with `ADMIN_PASSWORD_HASH`, from an address `ADMIN_ALLOW`
  lets in). Every file there also has *Save the copy in use*, to download
  the one in use now as a starting point.

Either way:

- **Yours is never replaced by a download**, whether `FETCH` is on or off.
  `FETCH: "false"` only stops the downloads of the files you have not given.
- **It is checked first.** Every line must read as the file's (blank lines
  and comments aside). A file that is not text, is empty, or has a line that
  does not read is refused, saying which line and what is on it: a start
  with such a named file stops, and an upload is refused with the copy in
  use kept. An upload that is taken says what it holds: "346 entities",
  "50,023 calls", "12 CQ words and 9 reports".
- **Edit it and it is read again**, within a few seconds, with no restart,
  on Linux and Windows alike. A change that does not read is not loaded:
  the copy in use is kept, the log says why, and the Resources tab shows the
  problem until the file is put right.
- **An upload is kept** in `./cache/ubersdr-skimmer/own/` (or over the file
  you named for it) and used at every start, before any download. *Remove
  the upload* on the Resources tab takes it back from the next start.

## Ports

| Port | |
|---|---|
| 6101 | the web page; UberSDR proxies it at `/addon/skimmer/` |
| 7300 | DX-cluster telnet, `skimmer:7300` on the Docker network. Not published on the host; uncomment `ports:` in the compose file to publish it (the dxcluster addon may already use 7300 there) |
| 7301 | RTTY's spots, as RTTY Skimmer Server's telnet, `skimmer:7301`. Not published either |
| 7302 | JTTY's spots, in the same lines, `skimmer:7302`. Not published either |
| 7303 | every mode's spots, `skimmer:7303`, in RBN's own telnet lines (telnet.reversebeacon.net's): the mode after the call (CW, RTTY, JTTY, PSK31, PSK63, PSK125, QPSK31, FT8, FT4, FT2, JS8, WSPR, FST4W), frequencies to 10 Hz, a digital spot at its dial with its grid where CW's speed goes, beacons labelled. Not published either |

## Decodes to WSJT-X programs

`--wsjtx-out HOST:PORT` (`WSJTX_OUT` in the compose file) sends every FT8,
FT4, FT2, WSPR and FST4W decode to a program that takes WSJT-X's UDP messages,
such as GridTracker or JTAlert, byte for byte as WSJT-X sends its own to its
"UDP Server". WSJT-X's port is 2237. A multicast group (e.g.
`239.255.0.1:2237`) works too; its TTL is 1, as WSJT-X's, unless you set
`--wsjtx-out-ttl`.

- The skimmer is one instance, Id `UberSDR Skimmer` (`--wsjtx-out-id`), for
  every band. Each dial's decodes come between two Status messages, one
  "decoding" and one not, as WSJT-X sends them around a decode. That Status
  carries the dial, the mode and the band (as the configuration name).
- FT8, FT4 and FT2 decodes go as Decode messages, with the decode line's
  marker as the mode (`~` FT8, `+` FT4) and the message text as WSJT-X gives
  it. FST4W decodes go as Decode messages too (marker `` ` ``), and WSPR
  decodes as WSPRDecode messages.
- JTTY, PSK, JS8, CW and RTTY are not sent, because WSJT-X sends none of them.
- A Heartbeat goes every 15 s, and a Close when the skimmer stops.
- The program's replies are read only for the protocol's schema number.
  Commands such as Reply and Halt Tx do nothing here.
- A host that does not resolve at startup is tried again every 15 s, and the
  log says so once. Startup logs where the decodes go. Nothing is logged
  when the program on the other end is closed or not running: the decodes
  just go unheard until it is back.

## The feed: every spot and the skimmer's health, for your own program

`/api/feed` is a stream your own program can read: every spot the skimmer
validates, in every mode (CW, RTTY, JTTY, PSK, FT8, FT4, FT2, WSPR, FST4W, JS8),
in one JSON form, with what QRZ has of the call when it has been looked up;
and every 10 seconds the skimmer's health, with a status to alert on. It is
like having the decoders running in your program: spots are sent as they
are made, never held back as repeats (nothing is held for 5 minutes as it is
for RBN and telnet).

It is a [Server-Sent Events](https://developer.mozilla.org/en-US/docs/Web/API/Server-sent_events)
stream on the web port, so any language can read it: an HTTP GET that stays
open, one message after another.

**Where.** Through UberSDR, at the addon's address:

```
curl -N http://<receiver>/addon/skimmer/api/feed
```

From another container on UberSDR's Docker network, `http://skimmer:6101/api/feed`.
The page's Telnet tab shows the address as your browser reaches it, under
Help, with the programs reading the feed now (where from, what they asked
for, what they have been sent), and Connect there makes the page an example
consumer, showing each message as your program would get it.

**Choosing.** `?types=spot,health` the message types; `?modes=CW,FT8` spots
of these families or modes (a family takes all its modes); `?bands=20,40`
spots on these bands:

```
curl -N 'http://<receiver>/addon/skimmer/api/feed?types=spot&modes=CW,FT8&bands=20,40'
```

### Messages

Each message is an event named by its type, its data one line of JSON whose
`type` says the same, first; a blank line ends it, and a line starting with a
colon is a keepalive (every 15 seconds) to ignore. More types may come: **a
program is to ignore types, and fields, it does not know.** Each message's
`v` is the version of its type's form, raised only if a field changes
meaning or goes.

```
id: 1791639174496
event: spot
data: {"type":"spot","seq":1791639174496,"v":1,"t":1791639189,"spotter":"M9PSY","family":"CW","mode":"CW","band":"20","freq_hz":14018995.5,"call":"HG0R","snr":37,"spot_type":"CQ","wpm":27,"entity":"Hungary","continent":"EU","qrz":{"call":"HG0R","name":"...","country":"Hungary","grid":"JN97ma","lat":47.5,"lon":19.04,"lotw":true,...}}
```

**`spot`**, one a validated spot:

| Field | |
|---|---|
| `seq` | its id, ascending (also the event's id) |
| `t` | when heard, UTC Unix seconds; FT, WSPR and JS8: the start of the cycle or period it was sent in |
| `spotter` | this skimmer's call |
| `family` | `CW`, `RTTY`, `JTTY`, `PSK`, `FT`, `WSPR` or `JS8` |
| `mode` | within the family: `FT8`, `FT4`, `FT2`, `WSPR-2`, `FST4W-300`, `JS8-Turbo`, `PSK31`...; for CW, RTTY and JTTY the family |
| `band` | metres, without the m: `"20"`, `"630"` |
| `freq_hz` | the signal's frequency, Hz (CW, RTTY, JTTY and PSK to 0.1 Hz) |
| `call`, `snr` | the sender, and its SNR in dB (PSK, FT, WSPR and JS8 in 2500 Hz) |
| `spot_type` | `CQ`, `DE`, `BEACON`, `NCDXF` or `HEARD` |
| `wpm` / `baud` | CW's speed / RTTY's, JTTY's and PSK's |
| `locator` | the sender's own, when it sent one |
| `dbm`, `spread_hz` | WSPR's power; WSPR's and FST4W's spread |
| `message`, `dt` | FT's and WSPR's decoded text, as the decoder printed it (FT's the call's strongest decode in the cycle), and its time offset, s |
| `drift` | WSPR's drift, Hz a minute (not FST4W's) |
| `dial_hz` | FT's, WSPR's and JS8's dial, Hz: `freq_hz` less it is the audio offset |
| `entity`, `continent` | the sender's country and continent, by cty.dat |
| `country_code` | its country's ISO 3166-1 alpha-2 code, when it has one |
| `cq_zone`, `itu_zone`, `utc_offset` | cty.dat's zones and local time's offset from UTC (hours, east positive) |
| `lat`, `lon`, `loc_source` | where it is: its own locator (`locator`), else QRZ's position where it applies (`qrz`), else its country's middle (`cty`) |
| `km`, `bearing` | how far and which way from the receiver (UberSDR's GPS position, else the skimmer's locator) |
| `qrz` | QRZ's record of the call, when the skimmer has it: `call` (QRZ's, the home call), `name`, `city`, `county`, `state`, `country`, `grid`, `lat`, `lon`, `geoloc`, `tz_iana` (the time zone there, UberSDR's), `license`, `qsl`, `lotw`, `eqsl`, `mqsl`, `dxcc`, `cq_zone`, `itu_zone`, `born`, `url`, `image`, `at` (when QRZ answered), and `home_only`, true when the call signs from elsewhere (`EA5/G4ABC`, `/MM`) so the place is its home station's |

Fields are left out where they do not apply. `qrz` comes from the skimmer's
QRZ lookups (UberSDR's, or `--qrz-user`), never asked for by the feed: CW,
RTTY and JTTY calls are looked up as they are spotted, so a call's first spot
may come before QRZ answers; FT, WSPR and JS8 calls, too many to look up,
have it only when already looked up.

**`health`**, every 10 seconds, and the latest to a new reader at once:

| Field | |
|---|---|
| `status` | `ok`, `warn` or `error`: the one to alert on |
| `problems` | what makes it so, each a `level`, `part` (`receivers`, `receiver 20`, `decoder FT8 20`, `rbn`, `pskreporter`, `wsprnet`, `cpu`) and `text` |
| `cpu` | `percent` of the machine the skimmer and its decoders take, `cores`, and cores busy: `skimmer`, `decoders` |
| `memory` | bytes: `rss`, `own`, `decoders` |
| `receivers` | `up` of `total`: the IQ streams sending samples |
| `spots` | by family: `total` sent on the feed, and in the `last_min` |
| `reporters` | `rbn`, `pskreporter`, `wsprnet`, those running: sent, failed (and in the last minute), queued, `last_error` |
| `version`, `uptime_s` | |

An error: no receiver sending samples, or RBN taking nothing for 10 minutes
with spots waiting. A warning: a receiver or FT decoder down, a failure
sending to RBN, PSK Reporter or wsprnet in the last minute (wsprnet's until
an upload succeeds), or the machine's CPU 90% busy. No message for 30
seconds: take the skimmer as down.

**`gap`**: `{"type":"gap","since":ID,"oldest":ID}`, spots missed and no
longer kept (see Resuming).

### Resuming

A program that reconnects with the last id it read, as the header
`Last-Event-ID: ID` (a browser's EventSource sends it itself) or `?since=ID`,
gets the spots it missed while they are still kept (the last 8 MB: minutes
on a busy FT8 day, hours of CW), then those to come. If some are no longer
kept, or the skimmer has restarted, a `gap` comes first. A program 16 MB
behind is disconnected, to reconnect and resume.

### An example consumer

An example to start your own from, Python 3 with nothing to install: it
prints each spot (with the operator's name when QRZ's record is there), and
the health when it is not `ok`, resuming where it left off after a dropped
connection. Your program can do what it likes with the messages: log them,
store them, map them, alert on the health.

```python
import json, time, urllib.request

URL = "http://<receiver>/addon/skimmer/api/feed"
last_id = None  # where to resume from after a reconnect

while True:
    headers = {"Last-Event-ID": last_id} if last_id else {}
    try:
        with urllib.request.urlopen(urllib.request.Request(URL, headers=headers), timeout=60) as r:
            event, data = None, []
            for raw in r:
                line = raw.decode("utf-8").rstrip("\r\n")
                if line.startswith("id: "):
                    last_id = line[4:]
                elif line.startswith("event: "):
                    event = line[7:]
                elif line.startswith("data: "):
                    data.append(line[6:])
                elif line == "" and data:  # a blank line ends a message
                    msg = json.loads("\n".join(data))
                    if event == "spot":
                        name = msg.get("qrz", {}).get("name", "")
                        print(msg["call"], msg["mode"], msg["band"], msg["freq_hz"], msg["snr"], name)
                    elif event == "health" and msg["status"] != "ok":
                        print("health:", msg["status"], msg["problems"])
                    # any other type: ignored
                    event, data = None, []
    except OSError as e:
        print("reconnecting:", e)
        time.sleep(3)
```

In JavaScript (a browser, or Node 22 and later), an EventSource does the
reading, the reconnecting and the resuming itself:

```js
const es = new EventSource("http://<receiver>/addon/skimmer/api/feed?types=spot,health");
es.addEventListener("spot", (e) => {
  const s = JSON.parse(e.data);
  console.log(s.call, s.mode, s.band, s.freq_hz, s.snr, s.qrz?.name ?? "");
});
es.addEventListener("health", (e) => {
  const h = JSON.parse(e.data);
  if (h.status !== "ok") console.warn(h.status, h.problems);
});
```

### /api/health: for a health check

A plain GET for Docker's `HEALTHCHECK` or a monitor, answered at once:
`{"live":true,"problems":[],"status":"ok","health":{...}}`, `health` being
the latest `health` message (null for the first 10 seconds) and `status` its
status.

It is **503** only when the skimmer itself is stuck, which a restart would
mend: its state not gathered for 30 seconds (the web page's ticker), or a
stream inside its decoders for 60 seconds (a block of IQ takes
milliseconds); `problems` says which. A receiver away, or RBN, PSK Reporter
or wsprnet failing, is never one: the streams reconnect by themselves (an
UberSDR stream that sends no IQ for 15 seconds is dropped and made again),
and restarting would not bring a receiver back. `?ready` is 503 also while
the health's status is `error` (no receiver sending samples), for a monitor
that should say so; it is not for a container's health check.

The image's `HEALTHCHECK` asks for `/api/health` every 30 seconds. Docker
only marks a container unhealthy; it does not restart it.

## MQTT

Two ways, either or both.

**Through UberSDR** (`MQTT_UBERSDR`, on by default in Docker; `--mqtt-ubersdr`):
the skimmer, as UberSDR's addon, publishes through the receiver's own MQTT
connection, under `ubersdr/metrics/addons/skimmer/`:

| Topic | Retained | What |
|---|---|---|
| `health` | yes | [the feed's health message](#messages): status and problems, CPU, memory, receivers, spots a minute by family, the reporters' counts. Every minute, at once when its status changes |
| `rbn_watch` | yes | with `RBN_WATCH`: RBN Watch's live view, below. Every minute |
| `status` | yes | UberSDR's: `online` while these come, `offline` five minutes after they stop |

It sends no spots: UberSDR already publishes the skimmer's spots on its own
topics (`cw_spots/BAND`, `digital_modes/MODE/BAND`), read from the feed. With
Home Assistant discovery on in UberSDR, the figures are entities of their own
device under the receiver's: the status, RBN Watch's bust rates (15 min, 1 h,
24 h) and busts, RBN's network and median node bust rates, our rank, the last
bust and whether RBN's feed is connected, spots a minute, the spots sent to
RBN and PSK Reporter (when they are on), receivers, CPU, memory, uptime and
version.

**To your own broker** (`MQTT`, `--mqtt`): everything, under
`ubersdr-skimmer/CALLSIGN/` (`MQTT_TOPIC`):

| Topic | Retained | What |
|---|---|---|
| `status` | yes | `online`; `offline` as the skimmer stops, or as the broker's Last Will when it goes without saying |
| `health`, `rbn_watch` | yes | as above |
| `spots/MODE/BAND` | no | every spot of every mode (`CW`, `RTTY`, `JTTY`, `PSK31`, `FT8`, `FT4`, `FT2`, `WSPR-2`, `FST4W-120`..., `JS8-Normal`...; band `20`, `40`...), in [the feed's form](#messages) with `"spotted"`: `true` if it went out (telnet, RBN, PSK Reporter), `false` if held back as a repeat (by `--spot-hold` for CW, RTTY and JTTY; once a call, band and mode in 2 minutes for FT, WSPR and JS8) |

With `MQTT_HA`, the same Home Assistant entities, by MQTT discovery on that
broker. Run as a program, the settings page's Reporting step (the setup
wizard's, and the Config tab's Edit) has the broker's fields, off until a
broker is given, and a Test button that connects and logs in, saying what
the broker answered. A broker away is tried again, 2 seconds doubling to a minute, for as
long as it takes; spots meanwhile wait (the newest 4,096). The web page's
Resources tab shows the connection: connected or why not, messages and spots
sent, waiting and dropped.

`rbn_watch`, the RBN Watch tab's live view (never its Whole days page):

```json
{"t":1795283378,"spotter":"MM9PSY","software":"UberSDR Skimmer","connected":true,"since":1795280112,
 "judged_to":1795281600,"per_min":1114.8,"nodes":217,
 "windows":{"15m":{"s":900,"spots":72,"busts":1,"bust_pct":1.389,"rank":69,"rated":98,"rank_spots":12,"min_spots":20,
                   "rbn_spots":5574,"rbn_busts":54,"rbn_bust_pct":0.969,"median_pct":0.0,"nodes":217},
            "1h":{...},"24h":{...}},
 "kinds":{"merged":1},
 "last_bust":{"t":1795283227,"khz":3536.9,"call":"EA5M","real":"EA5OH","skimmers":23,"spots":1,"kind":"merged",
              "final":false,"snr_db":8,"wpm":38,"others_wpm":38},
 "busts":[...]}
```

| Field | |
|---|---|
| `windows` | `15m`, `1h`, `24h`: our CW spots on RBN and how many were busted, the rate in %; our `rank` among the `rated` nodes with `min_spots` or more (lowest rate first; null with too few of ours); RBN's spots, busts and rate, its median node's rate (null with too few nodes) |
| `kinds` | how our busts in 24 hours were misspelt (as the tab names them) |
| `busts`, `last_bust` | our newest ten busts: the call, the `real` one, its skimmers, our spots of it, the kind, whether the verdict is `final` (half an hour after the spot), our SNR and speed, and the other skimmers' speed for the real call |

`bust_pct`, `rank`, `median_pct` and `rbn_bust_pct` are null, not 0, when there
is nothing to rate.

## Helper scripts

In `~/ubersdr/skimmer`:

| Script | |
|---|---|
| `start.sh` | start the container |
| `stop.sh` | stop it |
| `restart.sh` | stop and start it, applying changes to `docker-compose.yml` |
| `update.sh` | run the installer again: the latest image and scripts (`docker-compose.yml` is kept) |

Logs: `docker logs -f skimmer`.

---

## Running the program yourself: every source of IQ

Without Docker, the skimmer is one file that needs nothing installed beside
it, its reference files (cty.dat, MASTER.SCP and the like) included: built
in, and replaced by the latest downloaded unless `--no-fetch`. Download it from
[Releases](https://github.com/madpsy/ubersdr_skimmer_public/releases/latest):
`ubersdr-skimmer-linux-x86_64`, `ubersdr-skimmer-linux-aarch64` (Raspberry Pi
and other 64-bit ARM), `ubersdr-skimmer-linux-armhf` (a Raspberry Pi 3B or
later on a 32-bit OS, as a FlyDog SDR runs; without the neural networks, so
no `--ft8-nn` or `--cw-nn`), `ubersdr-skimmer-windows-x86_64.exe` or
`ubersdr-skimmer-macos-aarch64` (a Mac with Apple Silicon, macOS 11 or later;
signed and notarised: `chmod +x` it and run it from Terminal). It takes its IQ
from an UberSDR receiver (`--url`), a recording (`--input`), or radios:
`--hpsdr`, `--ka9q`, `--kiwi`, `--hl2` and `--driver`, any number of them and of any
kinds together, each with bands of its own (a KiwiSDR for 80 m beside a
radiod for 40 m; no band on two radios), and beside an UberSDR receiver too
(`--url URL --bands 40 --kiwi kiwisdr.local --bands 80`: the options before
the first radio are the receiver's, a radio's those after it). Live, spots go to telnet port 7300 and the web page is at
`http://localhost:9101/`; `--help` lists every option.

| Source | Option | Runs on | Radios | Streams | Example |
|---|---|---|---|---|---|
| UberSDR receiver | `--url URL` | Linux, Windows, macOS | any UberSDR receiver you can reach | one session per band, iq48–iq384 | `--url http://sdr.example.com:8080 --bands all` |
| HPSDR radio | `--hpsdr IP` | Linux, Windows | Hermes Lite 2, Hermes, Angelia, Orion, ANAN, Red Pitaya, UberSDR's HPSDR bridge | one of the radio's receivers per band, iq48–iq384; on Windows, shared with CWSL tools with `--cwsl` | `--hpsdr 192.168.1.50 --mode iq192 --bands 80,40,30,20` |
| ka9q-radio | `--ka9q STATUS` | Linux (radiod's host, or the same LAN) | whatever radiod's front end is: RX888, Airspy, Airspy HF+, SDRplay, HackRF, RTL-SDR, FUNcube... | one radiod channel per band, iq48–iq384, made beside its others | `--ka9q hf-status.local --bands all` |
| KiwiSDR running [kiwi-offload](https://github.com/madpsy/kiwi-offload/) | `--kiwi HOST` | Linux, Windows, macOS | a KiwiSDR 1 or 2 running kiwi-offload, which replaces its stock firmware and software (a stock KiwiSDR cannot be used) | one of its wideband receivers per band, each slice as wide as the band (8–14 bits), resampled to a multiple of 12 kHz | `--kiwi kiwisdr.local --bands all` |
| SDRplay RSP | `--sdrplay SERIAL` | Linux, Windows, macOS (with the SDRplay API or OpenRSP installed; in the Docker image) | RSP1, RSP1A, RSP1B, RSP2, RSPduo (each tuner a radio), RSPdx, RSPdx-R2 | one window of the RSP (1.4 MHz for one band; 4.8 MHz at 14 bits or 6.5 MHz at 12 for several), each band cut out of it as a stream of its own; the skimmer's own AGC | `--sdrplay 1A0001 --bands 30,20` |
| Airspy HF+ | `--airspyhf SERIAL` | Linux, Windows, macOS (its library built in; on Windows, WinUSB) | HF+ Dual Port, HF+ Discovery | one stream of it (up to 1180 kHz on firmware R6, 730 kHz before), one band, cut out of it as a stream of its own; its own AGC | `--airspyhf any --bands 20` |
| Airspy R2, Airspy Mini | `--airspy SERIAL` | Linux, Windows, macOS (its library built in; on Windows, WinUSB, which `--airspy-driver install` puts on it) | Airspy R2, Airspy Mini: from 24 MHz up (12 m to 70 cm); untried on a real one | one stream of it (2.5 MS/s from an R2, 3 from a Mini, 12 bits), one band, cut out of it as a stream of its own; the skimmer's own AGC | `--airspy any --bands 2` |
| RTL-SDR | `--rtlsdr SERIAL` | Linux, Windows, macOS (its driver built in; on Windows, WinUSB, which `--rtlsdr-driver install` puts on it) | RTL-SDR Blog V4 and V4L (HF by their upconverter), V3 and other R820T dongles (HF by direct sampling); those with an older tuner take the bands it reaches (E4000: 4 m, 2 m, 70 cm; FC0012, FC0013: 12 m and up; FC2580: none) | one 2.4 MS/s stream of it (1.92 MHz used), one band, cut out of it as a stream of its own; the skimmer's own AGC | `--rtlsdr any --bands 20` |
| RX888 MkII | `--rx888 SERIAL` | Linux, Windows, macOS (its driver and firmware built in; on Windows, WinUSB, which `--rx888-driver install` puts on it) | RX888 MkII, on USB 3 | its ADC's one stream, 0–30.4 MHz at 64.8 MS/s (160–10 m) or to 60.9 MHz at 129.6 (6 m too), every band cut out of it as a stream of its own; its AGC | `--rx888 any --bands all` |
| Microtelecom Perseus | `--perseus SERIAL` | Linux, Windows, macOS (its driver and firmware built in; on Windows, WinUSB, which `--perseus-driver install` puts on it) | Perseus, on USB 2 or later | one stream of it (2 MS/s, 1.6 MHz used, 24 bits), one band, 10 kHz to 40 MHz, cut out of it as a stream of its own; its preselector set for the band; the skimmer's own AGC | `--perseus any --bands 20` |
| Hermes Lite 2 on hermeslite2's [kiwi-offload gateware](https://github.com/madpsy/hermeslite2/) | `--hl2 IP` | Linux, Windows, macOS | a Hermes Lite 2 flashed with `hl2b5up_ko.rbf` (15 receivers; on its stock gateware use `--hpsdr`) | one of its 15 receivers per band, each as wide as what is skimmed there, at 16 bits, resampled to a multiple of 12 kHz; its own AGC; a 10 MHz reference in, 10 or 76.8 MHz out | `--hl2 192.168.1.50 --bands all` |
| Skimmer Server driver | `--driver DLL` | Windows | any radio CW Skimmer Server drives (QS1R, HermesIntf radios, ...) | one of the radio's receivers per band, iq48–iq192; shared with CWSL tools | `--driver C:\Radios\Qs1rIntf.dll --bands 40,30,20` |
| Recording | `--input FILE` | Linux, Windows, macOS | raw IQ as `--record` writes it | one stream | `--input 40m.cf32 --rate 96000 --freq 7020000` |

A radio that cannot be reached as the skimmer starts (`--hpsdr`, `--ka9q`,
`--kiwi`, `--hl2`, `--sdrplay`, `--airspyhf`, `--airspy`, `--rtlsdr`, `--rx888`, `--perseus` or `--driver`: off, not up yet, its address wrong, another program
using it) does not stop it.

- **With other radios (or an UberSDR receiver) that do answer**, they skim as
  usual and the missing one's bands are skipped, some 10 s after it first
  failed. The log says `radio 2: ERROR: ... is missing: ... NOT SKIMMED: 20 m`,
  and every tab of the web page has a red notice saying which, why and which
  bands. It is tried again every 10 s, and once it answers the skimmer
  restarts by itself to skim with it (a few seconds' gap on the other bands;
  one that keeps coming and going restarts it less and less often, at most
  every 15 minutes). A UberSDR receiver beside radios is treated the same. A
  radio that answers but cannot do what is asked of it (too few receivers,
  the wrong gateware) is skipped too, saying so. The FT8, WSPR and other
  dials on the skipped bands are left out meanwhile. Other settings can still
  be changed on the Config tab, and the radio removed there if it is gone for
  good.
- **With none that answers** (one radio alone, or all of them missing), it is
  tried again every 5 s until one does, and the skimmer then starts.
  Meanwhile the log says which and why (again once a minute), and the web
  page, on its usual port, says so too, with the Config tab's editor to put a
  wrong setting right (saving restarts the skimmer).

A radio lost while the skimmer runs stops only its own bands, which go on
once it is back. A setting that can never work (a band on two radios, two
bands too far apart for one dongle) still stops the start, saying why.

### The quickest start: no arguments, the setup wizard

Run it with no arguments (on Windows, double-click the `.exe`) and open
`http://localhost:9101/`:

```
./ubersdr-skimmer-linux-x86_64
```

With no config file yet it has nothing to skim, so the web page is a setup
wizard, in this order:

1. **An admin password** (or **Generate one** and **Copy** it). It protects the
   settings from then on. Until it is set, only a private address (your LAN,
   the host itself) may set it.
2. **The source.** **Scan the network** finds UberSDR receivers and HPSDR
   radios (Hermes Lite 2 and the like). You can also type a receiver's
   address, or name a ka9q-radio `radiod`, a KiwiSDR running
   [kiwi-offload](https://github.com/madpsy/kiwi-offload/) (which replaces its
   stock firmware and software; `kiwisdr.local` to start with, asked at once
   what it is), a Hermes Lite 2 on the kiwi-offload gateware (its address,
   **Test**, and its clock: its own crystal or a 10 or 76.8 MHz reference on
   CL1, and CL2's output off, 10 or 76.8 MHz), an SDRplay RSP (the SDRplay API checked layer by layer, each
   RSP a card: its tuners, its antenna input, **Test** to stream from it for
   two seconds and say the level), an Airspy HF+ (likewise: each HF+ a card,
   its firmware and widest band, **Test**), an Airspy R2 or Mini (likewise:
   its firmware, its bias tee, **Test**; WinUSB put on as it is chosen, on
   Windows), an RTL-SDR (likewise: each dongle
   a card, its tuner and how it reaches HF, its bias tee, **Test**; on
   Windows, choosing one puts WinUSB on it if it is not there, as **Install
   the driver** does), an RX888 MkII (likewise: each one a card, its USB, its
   rate and bias tee, **Test**, which loads its firmware if need be; WinUSB
   put on as it is chosen, on Windows), a Microtelecom Perseus (likewise:
   each one a card, its number, its preamp, **Test**; WinUSB put on as it is
   chosen, on Windows) or a recording.
   On Windows, a
   radio's CW Skimmer Server driver (DLL): the DLLs in this program's
   folder and Skimmer Server's are listed, each checked to be a Skimmer
   Server SDR driver (its exports and the DLLs it needs, 32- or 64-bit),
   and added to use; another folder or DLL by its whole path. Added, or on
   **Test**, it is loaded in a process of its own and asked what radio it
   is and how many receivers it has, never started.
   **+ Add another radio** adds the next beside it, of any kind, as many as
   you have.
3. **Bands**: each radio its own; a band another radio has moves with a
   click. A band a radio cannot tune (6 m on a Hermes
   Lite 2) is not offered.
4. **Decoders**: CW, RTTY, JTTY, each PSK mode, FT8,
   FT4, FT2, JS8, WSPR and FST4W. A band
   given a decoder is added to the bands skimmed if no stream would hold it.
5. **Station**: callsign, locator, name and location. A receiver's can be
   filled in from it. **Self spotting**, off, leaves the station's own call
   unspotted (it hears itself transmit); tick it to spot it.
6. **Reporting**: RBN (licensed amateurs only, under your own call), PSK
   Reporter, WSPRnet; QRZ.com lookups.
7. **Services**: the telnet and web ports, and the addresses admin is allowed
   from.
8. **Review**: the file and the command line it stands for. **Save and start**
   writes it and starts the skimmer from it.

Each **Next** checks the settings so far as a start from them would: the
streams are planned with the radios and receiver that were found, and any
that were not scanned are asked. So a radio's bands that need more receivers
than it has are said at Bands, and a radio that does not answer is said
before anything is saved. A file the wizard saves starts.

The file is `~/.config/ubersdr-skimmer/config.json` (macOS too; Windows
`%APPDATA%\ubersdr-skimmer\config.json`). Every later start with no arguments
runs from it. Change it on the web page's **Config** tab: **Edit settings**,
behind the admin password, checked the same way, then **Save and restart**.
**Add or change radios** there adds another SDR, gives it bands (or takes
them off, or moves them between radios), swaps one for another or removes it:
[how](config-file.md#several-radios-added-swapped-and-removed).

- **Any argument means no wizard.** Started with options (`--url ...`,
  `--hpsdr ...`, or Docker's variables), the skimmer runs from them and the
  Config tab only shows the settings: change the options and restart. Without
  `--admin-password-hash` nobody can do anything from the page; with it,
  Restart is the only thing.
- **A config file of your own:** `--config FILE` (no other option with it),
  or `--write-config FILE OPTIONS...` to turn a command line that works into
  one. The [config file reference](config-file.md) has every key.
- **Docker and the UberSDR addon** never show the wizard: they are set up by
  their variables (or `CONFIG`, [above](#a-config-file-instead)).

### The station

Away from a receiver there is nowhere to take the station from. Give `--call`,
and for RBN (`--rbn`) also `--name`, `--qth` and `--locator`. `--pskreporter`
reports to PSK Reporter as well (off by default; it needs `--call` and
`--locator`), and `--pskreporter-antenna` names the antenna.

The station's own call is never spotted, in any mode or anywhere: when it
transmits, the skimmer hears it strongly, and on its harmonics too, and
would spot it on bands it is not on. That is `--call` and the reporters'
calls (`--rbn-call`, `--psk-call`, `--wsprnet-call`), however written
(`MM3NDH/P`, `EA8/MM3NDH`). `--self-spotting` (`spots.self_spotting` in the
config file, Self spotting in the wizard's Station step) spots it as any other.

### From an UberSDR receiver (`--url`)

What the addon does, from any receiver you can reach:

```
ubersdr-skimmer-linux-x86_64 --url http://sdr.example.com:8080 --bands all --call M9PSY
ubersdr-skimmer-linux-x86_64 --url http://sdr.example.com:8080 --bands 40,30,20 --mode iq192 --password PW
```

`--mode` is `iq48`, `iq96` (default), `iq192` or `iq384`. Each band is a
session on the receiver; `--password` takes a password or the bypass password.
A band's streams start 2 kHz below it, with the rest of their width above,
where RTTY and the digital modes are, rather than centred (the same for
`--ka9q`; `--centre-streams` centres them).
With `--web`, the Radio tab is a 192 kHz session of its own, opened while a
page has it open (`--no-radio` for none, `--radio-password PW` to keep tuning
to those who know it), tuned within the range the receiver advertises.

### From an HPSDR radio on the network (`--hpsdr`, Linux and Windows)

An openHPSDR radio, spoken to directly at its IP address (or name, or MAC):
Hermes Lite 2, Hermes, Angelia, Orion, ANAN, Red Pitaya, or UberSDR's own
HPSDR bridge. The skimmer drives it as CW Skimmer Server's HermesIntf does, in
protocol 1 or 2, whichever the radio answers. Skimmer Server, its drivers and
Docker are not needed.

`--hpsdr-discover` lists the radios on this host's networks and exits:

```
$ ubersdr-skimmer-linux-x86_64 --hpsdr-discover
IP               MAC                Device      Board  Protocols  Gateware  Receivers     Up to  Attenuator      State
192.168.9.67     00:1c:c0:a2:3f:15  HermesLT        6  1          v72.8            10  38.4 MHz  none            idle
```

A MAC in place of the address is looked up the same way at start
(`--hpsdr 00:1c:c0:a2:3f:15`), so a radio given an address by DHCP is found
wherever it is.

```
ubersdr-skimmer-linux-x86_64 --hpsdr 192.168.1.50 --mode iq192 --bands 160,80,40,30,20,17,15,12 --call M9PSY
ubersdr-skimmer-windows-x86_64.exe --hpsdr 192.168.1.50 --mode iq96 --bands 40,30,20 --call M9PSY
```

- Each band of `--bands` takes one of the radio's receivers, as many as it
  says it has (a Hermes Lite 2 has 4, or 10 with the 10-receiver CIC
  gateware). If the bands need more, it says so.
- `--mode` is `iq48`, `iq96` (default), `iq192` or `iq384`. A radio that
  streams another rate is refused, and the message names the mode to use: a
  Hermes Lite 2 on the 10-receiver CIC gateware streams 192 kHz only, so it
  needs `--mode iq192`.
- `--hpsdr-protocol 1` or `2` insists on a protocol. `--hpsdr-att DB` fixes
  the step attenuator; by default it moves with ADC overloads, as HermesIntf
  moves it (on a Hermes, ANAN or Angelia, Orion, Orion2 or Saturn).
- Each band's streams are centred on what they skim, because a radio's
  decimating filters droop near the edges of its passband. `--low-streams`
  after an `--hpsdr` places them as an UberSDR's are instead: 2 kHz below
  the band, with the rest of their width above it for RTTY and the digital
  modes. The bottom of each band, the busiest CW, then sits near the edge.
- A radio busy with another program is left to it. If the radio goes quiet,
  it is started again.
- On Windows, `--cwsl` after an `--hpsdr` also shares that radio's receivers
  with CWSL tools (CWSL_DIGI, CWSL_File, Extio_CWSL, a Skimmer Server running
  CWSL_Tee...), as CWSL_Tee beside HermesIntf would: see
  [Sharing the IQ with CWSL tools](#sharing-the-iq-with-cwsl-tools). The
  radio serves one program, so this is how the others get its IQ too.
  `iq48`, `iq96` or `iq192` only.

```
ubersdr-skimmer-windows-x86_64.exe --hpsdr 192.168.1.50 --mode iq192 --bands all --cwsl --call M9PSY
```

- A receiver to spare (one more than the bands take) becomes the web page's
  **Radio tab**: a WebSDR of the radio, its spectrum and waterfall for
  everyone with the tab open, tuned and heard by one listener at a time (CW,
  USB, LSB, AM, synchronous AM, FM; Opus audio). `--radio-password PW`
  keeps tuning to those who know it; `--no-radio` leaves the receiver
  unused. Each `--hpsdr` radio with a receiver to spare has its own tab
  ("Radio 1", "Radio 2"), independent of the others; either option before
  any `--hpsdr` is every radio's, after one that radio's.

Several radios: give `--hpsdr` once per radio, each with bands of its own. The
`--bands`, `--freq`, `--mode` and `--freq-calibration` options after an
`--hpsdr` are that radio's (see
[Frequency calibration for each radio](#frequency-calibration-for-each-radio)).
One radio given twice (by address and name, or address and MAC) is refused,
as is a band given to two radios: their receivers would only split it.

```
ubersdr-skimmer-linux-x86_64 --call M9PSY \
  --hpsdr 192.168.1.50 --mode iq192 --bands 160,80,40,30 \
  --hpsdr 192.168.1.51 --mode iq192 --bands 20,17,15,12
```

### From ka9q-radio (`--ka9q`, Linux)

A [ka9q-radio](https://github.com/ka9q/ka9q-radio) `radiod` already running,
on a standalone install: an RX888 or any other front end radiod drives. The
skimmer makes its own IQ channels on it, one per band, beside the channels
it has. Nothing in radiod's config changes and radiod is not restarted, so it
runs alongside anything else using that radiod without
disturbing it.

```
ubersdr-skimmer-linux-x86_64 --ka9q hf-status.local --bands all --call M9PSY
ubersdr-skimmer-linux-aarch64 --ka9q hf-status.local --bands 80,40,30,20 --mode iq192 --call M9PSY
ubersdr-skimmer-linux-x86_64 --ka9q hf-status.local --bands 40,20 --ka9q-gain 10 --call M9PSY
```

- `STATUS` is radiod's status group, as `status =` in its config's `[global]`
  section names it (often `hf-status.local`), or the group's
  address. avahi is not needed: the name is turned into the address as
  radiod itself does it.
- radiod is asked what its front end covers, and bands beyond it are left
  out: an RX888 sampling at 64.8 MHz reaches 30 MHz, so `--bands all` there
  skims 160–10 m.
- `--mode` is `iq48`, `iq96` (default), `iq192` or `iq384`.
- The level: radiod's AGC by default, as its `iq` preset runs it.
  `--ka9q-agc off` or `--ka9q-gain DB` fixes the gain instead;
  `--ka9q-agc-hang S`, `--ka9q-agc-recovery DB`, `--ka9q-headroom DB` and
  `--ka9q-agc-threshold DB` tune the AGC.
- Samples come as 32-bit floats; `--ka9q-encoding s16` halves the traffic.
- The IQ goes to a multicast group of the skimmer's own, so none of radiod's
  other listeners receive it (`--ka9q-data NAME` names the group).
- radiod is taken to be on the same host, whatever its `ttl` (a
  `ttl = 0` keeps radiod's traffic on the loopback interface). For a
  radiod on another host, with its `ttl` above 0, give the interface it is
  reached on: `--ka9q-iface eth0`.
- `--bands`, `--freq-calibration` and the `--ka9q-` options after a `--ka9q`
  are that radiod's.
- The channels are closed when the skimmer stops. If it dies instead, radiod
  removes them itself within 10 s. If the IQ stops, the channels are made
  again.
- With `--web`, the Radio tab is a 192 kHz channel of its own on radiod,
  made while a page has the tab open (in a fraction of a second) and tuned
  within radiod's front end. `--radio-password` and `--no-radio` after a
  `--ka9q` are its own.

### From a KiwiSDR running kiwi-offload (`--kiwi`)

> **The KiwiSDR must be running [kiwi-offload](https://github.com/madpsy/kiwi-offload/),
> which replaces the KiwiSDR's stock firmware and software.** A KiwiSDR on its
> stock software cannot be used: `--kiwi` speaks kiwi-offload's `kbridge`, which
> the stock software does not have. kiwi-offload's README says how to install it
> and how to go back to the stock software.

A KiwiSDR (1 or 2) running kiwi-offload: its FPGA's wideband receivers, each a
slice of HF up to 1.48 MHz wide, streamed by its `kbridge` over the network.
The skimmer asks for one slice per band, as wide as the band, so every band
from 160 to 10 m is skimmed whole at once from one Kiwi. A FlyDog SDR (a
KiwiSDR clone on a Raspberry Pi) running kiwi-offload works the same way,
6 m too (see below).

```
ubersdr-skimmer-linux-x86_64 --kiwi kiwisdr.local --bands all --call M9PSY
ubersdr-skimmer-linux-aarch64 --kiwi 192.168.1.40 --bands 80,40,20 --kiwi-bits 14 --call M9PSY
ubersdr-skimmer-macos-aarch64 --kiwi kiwisdr.local --bands all --kiwi-width skimmed --call M9PSY
```

- `HOST` is the Kiwi's address or name (`kiwisdr.local`), or `HOST:PORT`
  for a kbridge not on its port 9073. kbridge is asked first what it is
  (nothing on the Kiwi changes): its receivers, what its links carry, its GPS.
- Each band's slice holds the whole band, at its edges in this station's
  IARU region (`--kiwi-region 1|2|3`; by default from `--locator`, else each
  band at its widest in any region). 10 m is 1.7 MHz, more than one slice:
  its slice is 28.000–28.310, its CW, digital and beacon part, everything
  the skimmer decodes there. `--kiwi-width skimmed` makes every slice only
  what is decoded in its band (its CW segment, its digital dials), which
  takes less of the Kiwi's links. 6 m is beyond a KiwiSDR (it receives to
  30 MHz).
- A FlyDog SDR: kbridge says what board it runs on, and the skimmer takes
  its figures from that: a 125 MHz ADC, to 62.5 MHz, so 6 m is skimmed too
  (its CW segment, beacons and digital dials, 49.998–50.500), and narrower
  slices than a KiwiSDR's. It has one link, of 52 Mbit/s: every band from
  160 to 10 m fits at `--kiwi-bits 8` (47 Mbit/s, region 1's edges); with
  6 m, 57. So in `--bands all` 6 m gives way to the other bands when they
  leave no room for it (said at the start); named (`--bands 6,20,40`), or
  with `--six-metres`, it stays. Its slice could hold 10 m whole, but at
  its whole link's worth: 10 m and 6 m are what is decoded there, as on a
  KiwiSDR.
- `--kiwi-bits 8|10|12|14` (default 12): bits per sample on the Kiwi's links.
  12 keeps about 72 dB under the strongest signal of each moment in a
  slice; 14 is more, and 17% more of the links. Whether the bands fit at the
  depth asked is checked at the start against what the Kiwi says its links
  carry (SPI 40, lanes 45, 87 Mbit/s in all on a stock kiwi-offload). Every
  band at 12 bits takes about 68 Mbit/s with region 1's edges, 77 with
  region 2's; at 14 bits, 79 and 90 (over). A plan that does not fit is
  refused, saying the depth that does, or that `--kiwi-width skimmed`
  would. The setup wizard shows each depth's cost as the bands are chosen.
- Each slice comes at the Kiwi's ADC clock over 2R, never a rate the
  decoders take: it is resampled on this host to a multiple of 12 kHz
  (flat across the band, the clock GPS-measured, so the rate is exact).
  The Kiwi tunes by its GPS-measured clock too, so frequencies need no
  calibration where it has GPS.
- kbridge serves one program at a time: krec, kiwi-offload's HPSDR bridge,
  or this skimmer. Another attached is said, with who it is. Its own
  standing slices are put aside while the skimmer has it and come back
  after. Listeners on the Kiwi's web page can still hear any band the
  skimmer takes, without a receiver of their own.
- The stream is UDP, 20 to 80 Mbit/s with every band: keep the Kiwi on the
  same network. The skimmer asks for a 32 MB receive buffer; on Linux the
  system caps it (`sysctl -w net.core.rmem_max=33554432` raises the cap), and
  a smaller one is said at the start. In Docker, `network_mode: host`.
  `--kiwi-data tcp` has it come on the TCP connection to kbridge instead:
  through an ssh tunnel (`ssh -L 9073:127.0.0.1:9073 ...`, then `--kiwi
  127.0.0.1`), or across a network that carries no UDP.
- With `--web`, the Radio tab is a 192 kHz slice of its own, made while a
  page has the tab open, where the Kiwi has a receiver to spare.
  `--radio-password` and `--no-radio` after a `--kiwi` are its own. The
  Resources tab shows each slice: its receiver, decimation, link, bits and
  rates, and what the Kiwi's links carry.
- If the stream stops (the Kiwi restarted, the network down), it is started
  again after 1 s, then twice as long each time up to 30 s.

### From a Hermes Lite 2 on the kiwi-offload gateware (`--hl2`)

> **The HL2 must be running hermeslite2's kiwi-offload gateware**
> ([github.com/madpsy/hermeslite2](https://github.com/madpsy/hermeslite2/),
> `firmware/hl2b5up_ko.rbf`; `hl2tool flash --latest` puts it on). On its
> stock gateware a Hermes Lite 2 is an HPSDR radio: skim it with `--hpsdr`.

The kiwi-offload gateware gives the HL2 15 receivers, each a slice of HF up
to 614 kHz wide at any rate from 38.4 to 768 kS/s, at 16 bits. The skimmer
drives the radio itself, with nothing else running: one receiver per band,
each as wide as what is skimmed there (its CW segment, its digital dials),
so every band from 160 to 10 m is skimmed at once, in about 49 Mbit/s.

```
ubersdr-skimmer-linux-x86_64 --hl2 192.168.1.50 --bands all --call M9PSY
ubersdr-skimmer-linux-aarch64 --hl2 192.168.1.50 --bands 80,40,20 --hl2-lna 30 --call M9PSY
ubersdr-skimmer-macos-aarch64 --hl2 192.168.1.50 --bands all --hl2-ref-in 10m --call M9PSY
ubersdr-skimmer-linux-x86_64 --hl2 192.168.1.50 --bands 80,40,20 --hl2-filter hpf --call M9PSY
```

- `IP` is the radio's address, or `IP:PORT` for one not on port 1024. It is
  asked what it is first (nothing changes): one not on the kiwi-offload
  gateware is refused, saying so; one streaming to another program is waited
  for (the radio stops a stream by itself some 4 s after the program that
  started it goes, so a skimmer restarted at once waits a few seconds).
- 10 m's receiver ends at 28.305 MHz (its CW, digital and beacons; no beacon
  is listed above 28.305), so it fits 384 kS/s. 6 m is beyond the HL2 (it
  receives to 38.4 MHz).
- The LNA is set by the skimmer's own AGC, from the ADC's peaks and clipped
  samples, which the radio sends with every datagram: it runs the HL2 hot,
  as it is meant to be run, raising the gain straight to where the loudest
  moments of the last 10 s reach just under full scale, cutting it on
  clipping (a few clipped moments in 10 s are allowed; static crashes on a
  quiet band are not chased), holding a ceiling under a gain that clipped.
  Each change is taken back out of the samples, so levels and SNRs hold
  across it. `--hl2-lna DB` (-12 to 48) fixes the gain instead.
- Its ADC clock is the radio's crystal, a few ppm off (`--freq-calibration`,
  `--auto-calibrate`), or a reference on CL1: `--hl2-ref-in 10m` (a GPSDO's
  10 MHz) or `76.8m` (another HL2's CL2). `--hl2-ref-out 10m|76.8m` puts
  one on CL2, to chain HL2s. The radio cannot say whether its clock locked,
  so each switch is checked by the ADC's rate against this host's clock: a
  reference that does not hold (none there, or the rate wrong) puts the
  crystal back and is tried again after a minute, doubling to 30. At exit
  the clock goes back to the crystal, CL2 off (`--hl2-ref-keep`: left as it
  is). The Resources tab shows the clock's state, the LNA, the ADC's peak
  and clipping, the radio's temperature and its clock's error against this
  host's.
- **The N2ADR filter board**, if one is fitted (the HL2's companion board of
  relays and filters), is set by the skimmer: see below. Without one,
  nothing changes.
- The radio's UDP has no checksum. Each datagram is checked as it comes (its
  length, its word count, each group's padding and fields); one changed on
  the way (a faulty network adapter, a dock's) is dropped, counted and said
  once a minute, and the receivers pick up again within 50 ms (the next
  SYNC group).
- With `--web`, the Radio tab is a receiver of its own, on while a page has
  the tab open.
- If the stream stops (the radio restarted, the network down), it is started
  again after 1 s, then twice as long each time up to 30 s.

#### The N2ADR filter board (`--hl2-filter`)

The N2ADR filter board has seven relays. One switches in a **high-pass
filter** that cuts below about 3 MHz: the medium-wave broadcast stations,
which are often the strongest signals an HF antenna picks up, and 160 m. With
them gone, the AGC can run the LNA hotter, so weak signals on the bands above
come up out of the radio's own noise. The other six switch in **low-pass
filters**, each cutting everything above its bands (160 m, 80 m, 60/40 m,
30/20 m, 17/15 m, 12/10 m). With no relay on, everything goes straight
through.

**By default (`auto`) the skimmer chooses them from the bands it skims**: the
high-pass filter when nothing below 80 m is skimmed, and the lowest low-pass
filter that still passes the highest band skimmed, so nothing skimmed is cut.

| Skimming | `auto` switches in | |
|---|---|---|
| 160 to 10 m (`--bands all`) | LPF 12/10 m | only what is above 29.7 MHz is cut; medium wave stays, as 160 m needs it |
| 80 to 10 m | LPF 12/10 m + HPF | medium wave and 160 m cut |
| 40 to 20 m | LPF 30/20 m + HPF | also everything above 14.35 MHz |
| 20 m alone | LPF 30/20 m + HPF | |
| 160 m alone | LPF 160 m | everything above 2 MHz |

`--hl2-filter` sets them instead:

| `--hl2-filter` | Relays | What it does |
|---|---|---|
| `auto` (the default) | chosen from the bands | as above |
| `none` | none | everything through, as with no board |
| `hpf` | high-pass | medium wave and 160 m cut, nothing else |
| `lpf160`, `lpf80`, `lpf60` (= `lpf40`), `lpf30` (= `lpf20`), `lpf17` (= `lpf15`), `lpf12` (= `lpf10`) | that low-pass filter | everything above that band cut |
| `160m`, `80m`, `60m`, `40m`, `30m`, `20m`, `17m`, `15m`, `12m`, `10m` | the band's low-pass filter, and the high-pass from 80 m up | the usual setting for that one band |
| `lpf40+hpf`, `0x44`, ... | as named | names, and numbers 0-0x7f (one bit a relay: 0x01 LPF 160 m ... 0x20 LPF 12/10 m, 0x40 HPF), joined by `+` |

The relays are set as the stream starts (and again after it restarts: the
radio may have been powered off) and read back from the board, and read again
every minute and set again if something else has changed them. With no board
fitted, the skimmer says so once (`no filter board`) and carries on. The
Resources tab shows what is switched in. The Radio tab's receiver can be tuned
anywhere, but the filters are chosen for the bands skimmed: tuned outside them,
it may hear little.

### From an SDRplay RSP (`--sdrplay`)

> **The SDRplay API must be installed**: SDRplay's own, 3.15 or later
> ([sdrplay.com/api](https://www.sdrplay.com/api/)), or
> [OpenRSP](https://openrsp.dev)'s, a drop-in for it. The Docker image has
> OpenRSP's ([An SDRplay RSP in Docker](#an-sdrplay-rsp-in-docker)).
> `ubersdr-skimmer --sdrplay-check` checks each layer (the RSP on USB, the
> API, its service, the RSPs it lists) and streams from each RSP for a
> moment, saying how to fix what is missing.

The RSP takes in one window of spectrum at a time, and every band given to
it must lie in that window: one band at 14 bits in 1.4 MHz, or several in
4.8 MHz at 14 bits (6 MS/s) or 6.5 MHz at 12 (8 MS/s), never fewer bits.
Each band is cut out of the window as a stream of its own, as wide as what is
skimmed there. Bands that no window holds are refused at the start, saying
the groups that one does: at 14 bits 160+80+60 m, 80+60+40 m, 40+30 m,
30+20 m, 20+17 m, 17+15 m, 15+12 m, 12+10 m; at 12 bits 160+80+60+40 m and
60+40+30 m too. More bands need more RSPs (or an RSPduo's other tuner).

```
ubersdr-skimmer-linux-x86_64 --sdrplay 1A0001 --bands 30,20 --call M9PSY
ubersdr-skimmer-linux-x86_64 --sdrplay any --bands 160,80,60 --sdrplay-antenna B --call M9PSY
ubersdr-skimmer-macos-aarch64 --sdrplay 223408D934:1 --bands 40 --sdrplay-antenna hiz --sdrplay 223408D934:2 --bands 20 --call M9PSY
```

- `SERIAL` is the RSP's serial number (`--sdrplay-check` lists them), or
  `any` for the only one plugged in. An RSPduo's tuner is `SERIAL:1` or
  `SERIAL:2`. Both tuners given, each with bands of its own, run it in its
  dual-tuner mode, where each tuner has 1.4 MHz: one band each. One tuner
  alone has the whole window.
- `--sdrplay-antenna` picks the input: `A` (the default), `B`, `C` or `hiz`,
  as the model has them (RSP2: A, B, Hi-Z; RSPduo: tuner 1 A or Hi-Z, tuner 2
  A; RSPdx and RSPdx-R2: A, B, C).
- The gain is the skimmer's own AGC: it keeps the ADC's level steady, by the
  IF gain first and the LNA when that runs out, and turns it down at once on
  an overload. Each change is taken back out of the samples, so levels and
  SNRs hold across it. `--sdrplay-gain GR:LNA` fixes it instead (IF gain
  reduction 20–59 dB, LNA state); `agc:LNA` keeps the LNA no lower than
  that state.
- Its FM broadcast and DAB notch filters are on where it has them
  (`--no-sdrplay-notches`: off).
- With `--web`, the Radio tab is a stream of its own, tuned anywhere in the
  window, on while a page has the tab open.
- An RSP unplugged, or the API's service restarted, is started again after
  1 s, then twice as long each time up to 30 s. Another program using it is
  waited for.

### 4 m, 2 m and 70 cm

`4`, `2` and `70cm` are skimmed where you ask for them, never by `all`: CW
and the beacons, RTTY, and, turned on as on any band, FT8, FT4, JS8, MSK144
and WSPR on their usual dials.

**Each needs a radio of its own.** No radio takes in two of them, or one with
an HF band, at once. Keep the radio your HF bands are on, and add one per
VHF or UHF band, on the setup wizard or the Config tab (**+ Add another
radio**, then click its band), or on the command line:

```
ubersdr-skimmer-linux-x86_64 --url http://ubersdr:8080 --rtlsdr any --bands 2 --msk144 2 --call M9PSY
ubersdr-skimmer-linux-x86_64 --rtlsdr 00000001 --bands 2 --rtlsdr 00000002 --bands 70cm --call M9PSY
ubersdr-skimmer-linux-x86_64 --sdrplay 223408D934:1 --bands 20 --sdrplay 223408D934:2 --bands 2 --call M9PSY
```

| Radio | 4 m | 2 m | 70 cm |
|---|---|---|---|
| RTL-SDR (`--rtlsdr`) | yes | yes | yes |
| SDRplay RSP (`--sdrplay`), or each tuner of an RSPduo | yes | yes | yes |
| Airspy R2 or Mini (`--airspy`) | yes, untried | yes, untried | yes, untried |
| Airspy HF+ (`--airspyhf`) | yes, untried | yes, untried | no |
| ka9q-radio (`--ka9q`) | where radiod's front end reaches | the same | the same |

- An SDRplay's Hi-Z input stops at 60 MHz, and an RSPdx's antenna C at
  200 MHz: use another of its inputs.
- An RSP's FM and DAB notch filters are on by default, and lie either side of
  2 m, the FM one next to 4 m: with no strong FM or DAB transmitter near,
  `--no-sdrplay-notches` may hear a little more there.
- **Calibrate it.** A clock 1 ppm out is 144 Hz out on 2 m and 432 Hz on 70 cm:
  spots are that far off, and WSPR, decoded within 200 Hz, may not be decoded
  at all. A dongle without a TCXO can be 50 ppm out. `--freq-calibration`
  after the radio sets it (the Config tab's Calibration too).
- A mode turned on for every band (`--ft8 all`) decodes these where they are
  skimmed.

### From an Airspy HF+ (`--airspyhf`)

> **Nothing to install**: the skimmer has Airspy's library (libairspyhf, its
> latest, with fixes no packaged copy has) and libusb built in. On Linux the
> user running it must be allowed to open the HF+: the udev rule in
> [An Airspy HF+ in Docker](#an-airspy-hf-in-docker). On Windows it needs
> WinUSB, which Windows normally puts on it itself (else Airspy's WinUSB
> driver, or Zadig). `ubersdr-skimmer --airspyhf-check` checks each layer
> (the HF+ on USB, whether it may be opened, its firmware and rates) and
> streams from each HF+ for a moment, saying how to fix what is missing.

An HF+ sends one stream, at the rates its firmware offers: firmware R6
(November 2026) up to 1475 kS/s, of which 1180 kHz is used; older firmware
912 kS/s (730 kHz). That holds one band: more bands need more HF+s. It takes
the slowest rate that holds the band, low IF where the firmware has it, and
the band is cut out of the stream as a stream of its own, as wide as what is
skimmed there. Its HF input reaches 31 MHz, and its VHF input (a connector
of its own on the Dual Port and the Discovery) 60 to 260 MHz: 4 m or 2 m, but
not 6 m or 70 cm. The band chooses the input. **4 m and 2 m have not been
tried on a real HF+**: if you have one, the output of
`ubersdr-skimmer --airspyhf-check`, and how it goes, would help.

```
ubersdr-skimmer-linux-x86_64 --airspyhf any --bands 20 --call M9PSY
ubersdr-skimmer-linux-x86_64 --airspyhf 3652DC2D6A7ED4BD --bands 40 --airspyhf-gain 12+preamp --call M9PSY
```

- `SERIAL` is the HF+'s serial number, 16 hex digits (`--airspyhf-check`
  lists them), or `any` for the only one plugged in.
- The gain is the HF+'s own AGC (`--airspyhf-gain agc`, the default;
  `agc:low` for its low threshold), or its attenuator fixed, `0` to `48` dB
  in 6 dB steps, with its AGC off. Add `+preamp` for its preamp, for a short
  or quiet antenna.
- With `--web`, the Radio tab is a stream of its own, tuned anywhere in the
  HF+'s stream, on while a page has the tab open.
- An HF+ unplugged, or silent, is started again after 1 s, then twice as
  long each time up to 30 s. Samples it loses are counted, and its streams
  started again from there.

### From an Airspy R2 or Mini (`--airspy`)

> **Not tried on a real one yet**: it is tested against Airspy's own library
> on a pretend radio. If you have an R2 or a Mini, please send us what
> `ubersdr-skimmer --airspy-check` says, and how it goes.
>
> **Nothing to install** on Linux or macOS: the skimmer has Airspy's library
> (libairspy) and libusb built in. On Linux the user running it must be
> allowed to open it: the udev rule in
> [An Airspy R2 or Mini in Docker](#an-airspy-r2-or-mini-in-docker). On
> Windows it needs WinUSB on it: `ubersdr-skimmer --airspy-driver install`
> puts it there (as Zadig would; Windows asks for an administrator's
> permission), and so does the setup wizard as you choose the radio.

It tunes from 24 MHz up: 12 m, 10 m, 6 m, 4 m, 2 m and 70 cm (see
[4 m, 2 m and 70 cm](#4-m-2-m-and-70-cm)), not the bands below. It sends one
stream, which the skimmer runs at the slower of its rates (2.5 MS/s from an
R2, 3 MS/s from a Mini, 12 bits). That holds one band, cut out of it as a
stream of its own: more bands need more radios. For an HF+, see
[From an Airspy HF+](#from-an-airspy-hf---airspyhf).

```
ubersdr-skimmer-linux-x86_64 --airspy any --bands 10 --call M9PSY
ubersdr-skimmer-linux-x86_64 --url http://ubersdr:8080 --airspy any --bands 2 --msk144 2 --call M9PSY
ubersdr-skimmer-windows-x86_64.exe --airspy-driver install
```

- `SERIAL` is its serial number, 16 hex digits (`--airspy-check` lists them),
  or `any` for the only one plugged in.
- The gain is the skimmer's own AGC (`--airspy-gain agc`, the default), as an
  [RTL-SDR](#from-an-rtl-sdr---rtlsdr)'s, or one of the radio's 22 gain steps
  fixed, `0` to `21`. Either may say where the gain is taken: `+linearity`,
  mostly after the first amplifier, stands strong signals better, and
  `+sensitivity`, mostly in it, hears weaker ones (`agc+linearity`). Without
  it the skimmer uses linearity to 6 m and sensitivity from 4 m up.
- `--airspy-bias-tee` puts 4.5 V on its antenna input, for an active antenna
  or a preamp; it is switched off again when the skimmer stops.
- With `--web`, the Radio tab is a stream of its own, tuned anywhere in the
  radio's stream, on while a page has the tab open.
- One unplugged, or silent, is started again after 1 s, then twice as long
  each time up to 30 s. Samples it loses are counted, and its streams started
  again from there.

### From an RTL-SDR (`--rtlsdr`)

> **Nothing to install** on Linux or macOS: the skimmer has the RTL-SDR
> Blog's driver (librtlsdr, its latest, with the V4's HF support) and libusb
> built in. On Linux keep the kernel's TV driver off it and let the user
> running it open it: the two files in
> [An RTL-SDR in Docker](#an-rtl-sdr-in-docker). On Windows it needs WinUSB
> on it: `ubersdr-skimmer --rtlsdr-driver install` puts it there (as Zadig
> would; Windows asks for an administrator's permission), and so does the
> setup wizard as you choose the dongle. Started without it, the skimmer
> skims with its other radios (or, with none, waits for it), its page offering
> **Install the driver**, and starts with it within seconds once it is on. `ubersdr-skimmer --rtlsdr-check` checks
> each layer (the dongle on USB, its driver, whether it may be opened, its
> tuner) and streams from each dongle for a moment, saying how to fix what is
> missing.

A dongle sends one 2.4 MS/s stream at 8 bits, of which 1.92 MHz is used: one
band, cut out of it as a stream of its own; more bands need more dongles.
Its DC spike is put 30 kHz below the band. For HF it needs an **RTL-SDR
Blog V4** (or V4L), whose upconverter brings HF in with the tuner's gain
control as on any band; an RTL-SDR Blog V3 (or any R820T dongle) reaches HF
by direct sampling, with no gain control and less sensitivity. These take
6 m, 4 m, 2 m or 70 cm too: see [4 m, 2 m and 70 cm](#4-m-2-m-and-70-cm).

A dongle with another tuner takes only the bands that reaches; the Config tab
offers no others, `--rtlsdr-check` says its range, and a band beyond it is
refused at the start:

| Tuner | Reaches | Bands |
|---|---|---|
| R828D (not a Blog V4) | 24–1766 MHz | 12 m and up |
| FC0012 | 22–948.6 MHz | 12 m and up |
| FC0013 | 22–1100 MHz | 12 m and up |
| E4000 | 52–1100, 1250–2200 MHz | 4 m, 2 m, 70 cm |
| FC2580 | 146–308, 438–924 MHz | none |

```
ubersdr-skimmer-linux-x86_64 --rtlsdr any --bands 20 --call M9PSY
ubersdr-skimmer-linux-x86_64 --rtlsdr any --bands 2 --ft8 --msk144 --call M9PSY
ubersdr-skimmer-linux-x86_64 --rtlsdr 00000001 --bands 40 --rtlsdr-bias-tee --call M9PSY
ubersdr-skimmer-windows-x86_64.exe --rtlsdr-driver install
```

- `SERIAL` is the serial number it was given (`--rtlsdr-check` lists them),
  or `any` for the only one plugged in. Dongles leave the factory with the
  same one (`00000001`): with two, give one its own with
  `rtl_eeprom -d 1 -s SKIM40`.
- The gain is the skimmer's own AGC (`--rtlsdr-gain agc`, the default). An
  8-bit dongle's best gain is where the antenna's noise just comes through
  over its own. More gain past that point lifts the noise floor as much as the
  signals and only costs headroom: the AGC climbs a step at a time while the
  floor rises clearly less than the gain, stops where it rises as much (and
  tries a step either way now and then), keeps the loudest signal 6 dB under full scale, and
  cuts at once when samples reach the ADC's ends. Each change is found in the
  samples and taken back out there, so the decoders see no step. Or
  `--rtlsdr-gain DB` fixes the tuner's gain (0–50 dB, its nearest step).
- `--rtlsdr-bias-tee` puts 4.5 V on its antenna input, for an active
  antenna; it is switched off again when the skimmer stops.
- With `--web`, the Radio tab is a stream of its own, tuned anywhere in the
  dongle's stream, on while a page has the tab open.
- A dongle unplugged, or silent, is started again after 1 s, then twice as
  long each time up to 30 s.
- `--rtlsdr-driver remove` takes the WinUSB package off again (and the
  certificate it was signed with); `--rtlsdr-driver status` says whether it
  is there, and the driver on each dongle.

### From an RX888 MkII (`--rx888`)

> **Nothing to install** on Linux or macOS: the skimmer has the RX888's
> driver (libusb) and its FX3 firmware built in, and loads the firmware
> whenever it finds the radio in its bootloader (powered up, or replugged).
> On Linux let the user running it open it: the udev rule in
> [An RX888 in Docker](#an-rx888-in-docker). On Windows it needs WinUSB on
> it: `ubersdr-skimmer --rx888-driver install` puts it there (as Zadig would;
> Windows asks for an administrator's permission), and so does the setup
> wizard as you choose the radio. Started without it, the skimmer skims with
> its other radios (or, with none, waits for it), its page offering **Install
> the driver**, and starts with it within seconds once it is on. `ubersdr-skimmer --rx888-check` checks each layer
> (the radio on USB, the firmware, the radio opened and its clock locked) and
> streams from it for a moment, saying how to fix what is missing.

Its 16-bit ADC samples the HF input directly: every band of `--bands` is cut
out of its one stream, 0–30.4 MHz at 64.8 MS/s (160 to 10 m, the default), or
to 60.9 MHz at 129.6 MS/s with 6 m too, for twice the USB traffic, CPU and
heat. It needs a USB 3 port (on USB 2 it carries 16.2 MS/s alone). Cutting
the bands out costs about a fifth of a core at 64.8 MS/s on a recent PC or
Mac, half a core on a Raspberry Pi 5; the Resources tab's CPU chart shows it
as RX888.

```
ubersdr-skimmer-linux-x86_64 --rx888 any --bands all --call M9PSY
ubersdr-skimmer-linux-x86_64 --rx888 any --bands all --rx888-rate 129.6 --call M9PSY
ubersdr-skimmer-windows-x86_64.exe --rx888-driver install
```

- `SERIAL` is the serial number it gives once its firmware runs
  (`--rx888-check` lists them), or `any` for the only one plugged in.
- The gain is its AGC (`--rx888-gain agc`, the default): once a second, the
  ADC's level is checked, and when it is outside −26 to −15 dBFS the VGA is
  set to bring it back to −20.5 dBFS. Each change is taken back out of the
  samples where it lands, so the decoders see no step. Or `--rx888-gain DB`
  fixes the VGA (−25 to 34 dB). `--rx888-attenuation DB` sets its attenuator
  (0–31.5 dB; the AGC never moves it), for a very strong antenna.
- `--freq-calibration` corrects its clock itself: the Si5351 that clocks the
  ADC is set for its crystal's true frequency, so every frequency and its
  sample rate are right. A calibration changed while it runs is applied as
  for any radio.
- `--rx888-bias-tee` powers its HF input, for an active antenna;
  `--rx888-dither` turns the ADC's dither on; `--rx888-no-randomiser` its
  output randomiser off (on by default: it keeps the ADC's digital noise off
  the bands); `--rx888-firmware FILE` loads an FX3 image of your own instead.
- With `--web`, the Radio tab is a stream of its own, tuned anywhere from 0.1
  MHz to the top of its stream, on while a page has the tab open.
- An RX888 unplugged, or silent, is started again after 1 s, then twice as
  long each time up to 30 s, its firmware loaded again if it comes back in
  its bootloader.
- `--rx888-driver remove` takes the WinUSB package off again (and the
  certificate it was signed with); `--rx888-driver status` says whether it is
  there, and the driver on each RX888.

### From a Microtelecom Perseus (`--perseus`)

> **Not yet tried on a real Perseus.** Its driver was written from
> Microtelecom's own open source library and tested against a simulated
> radio, which is sent, byte for byte, what that library sends. If you have
> one, please say how it goes.

> **Nothing to install** on Linux or macOS: the skimmer has the Perseus's
> driver (libusb), its firmware and its FPGA's configurations built in, and
> loads them as needed. On Linux let the user running it open it: the udev
> rule in [A Perseus in Docker](#a-perseus-in-docker). On Windows it needs
> WinUSB on it: `ubersdr-skimmer --perseus-driver install` puts it there (as
> Zadig would; Windows asks for an administrator's permission), and so does
> the setup wizard as you choose the radio. Microtelecom's own software, and
> others that use its driver, do not find the Perseus until
> `ubersdr-skimmer --perseus-driver remove` takes it off again.
> `ubersdr-skimmer --perseus-check` checks each layer (the radio on USB, its
> firmware, whether it may be opened, its number) and streams from each
> Perseus for a moment, saying how to fix what is missing.

A Perseus sends one stream, at most 2 MS/s at 24 bits, of which 1.6 MHz is
used, anywhere from 10 kHz to 40 MHz: one band, cut out of it as a stream of
its own (2200 and 630 m fit together); no 6 m. More bands need more Perseus,
each named by its number, each best on a USB port of its own (about 12 MB/s
each):

```
ubersdr-skimmer-linux-x86_64 --perseus any --bands 20 --call M9PSY
ubersdr-skimmer-linux-x86_64 --perseus 1234 --bands 40 --perseus 1301 --bands 20 --call M9PSY
ubersdr-skimmer-windows-x86_64.exe --perseus-driver install
```

- `SERIAL` is its number (`--perseus-check` lists them; `1234` or `01234`),
  or `any` for the only one plugged in.
- The gain is the skimmer's own AGC (`--perseus-gain agc`, the default),
  which moves its attenuator (0, 10, 20 or 30 dB): up at once when its stream
  nears full scale, down after a minute well under. Each change is taken back
  out of the samples, so the decoders see no step (the attenuator is a relay:
  you may hear it click). `--perseus-gain 0`, `10`, `20` or `30` fixes it.
  `+preamp` after any (`agc+preamp`) turns the ADC's preamplifier on, for a
  quiet or short antenna.
- Its preselector is set to the filter the band lies in; `--perseus-wideband`
  bypasses it.
- `--perseus-rate` is 2000 kS/s with the AGC, which then hears the strong
  signals beside the band too; with a fixed gain the slowest that holds the
  band. 125, 250, 500, 1000, 1600 or 2000 sets it.
- `--perseus-dither` turns the ADC's dither on.
- Taking in its stream and cutting the band out of it costs about 1% of a core
  on a recent PC, 2 to 3% on a Raspberry Pi 5.
- With `--web`, the Radio tab is a stream of its own, tuned anywhere in its
  stream, on while a page has the tab open.
- A Perseus unplugged, or silent, is started again after 1 s, then twice as
  long each time up to 30 s, its firmware loaded again if it lost its power.

### From a radio's CW Skimmer Server driver (`--driver`, Windows)

Any radio CW Skimmer Server drives, through the same driver, with
CWSL_Tee's job done as well:

```
ubersdr-skimmer-windows-x86_64.exe --driver C:\Radios\Qs1rIntf.dll --mode iq192 --bands 160,80,40,30,20,17,15,12 --call M9PSY
```

- `--driver` is the radio's Skimmer Server driver: the DLL you would put in
  Skimmer Server's directory (`HermesIntf.dll`, `Qs1rIntf.dll`, ...). It is
  the one a `CWSL_Tee.cfg` names on its first line. Skimmer Server and
  CWSL_Tee.dll are not needed.
- Each band of `--bands` takes one of the radio's receivers. The skimmer
  asks for no more than the radio has; if the bands need more, it says so.
- Each band's streams are centred on what they skim; `--low-streams` after a
  `--driver` places them 2 kHz below the band instead, as with `--hpsdr`.
- `--mode` is `iq48`, `iq96` (default) or `iq192`.

### From a recording (`--input`)

Raw interleaved IQ, as `--record` writes it (`cf32`) or 16-bit (`--format
cs16`), with its rate and centre frequency:

```
ubersdr-skimmer-linux-x86_64 --input 40m.cf32 --rate 96000 --freq 7020000 --call M9PSY
```

### HermesIntf and several radios through drivers

**HermesIntf** ([k3it/HermesIntf](https://github.com/k3it/HermesIntf/releases))
drives OpenHPSDR radios: Hermes, Hermes Lite 2, ANAN, Red Pitaya and others.
It takes the first radio that answers. To pin it to one radio, rename the DLL
with the radio's IP address or the last two bytes of its MAC address:
`HermesIntf_192.168.1.50.dll` or `HermesIntf_693c.dll`. For these radios,
`--hpsdr IP` does the same without the DLL, on Linux too, and on Windows
`--hpsdr IP --cwsl` shares the receivers' IQ with CWSL tools as `--driver`
does.

**Several radios.** Give `--driver` once per radio. The `--bands`, `--freq`,
`--mode`, `--freq-calibration` and `--cwsl-` options given after a
`--driver` are that radio's:

```
ubersdr-skimmer-windows-x86_64.exe --call M9PSY ^
  --driver C:\Radios\HermesIntf_192.168.1.50.dll --mode iq192 --bands 160,80,40,30,20,17,15,12 ^
  --driver C:\Radios\HermesIntf_192.168.1.51.dll --bands 10
```

Two radios on the same driver need a copy of the DLL each, as here: the same
`HermesIntf.dll` copied twice, each copy with its radio's IP address in the
name. The same DLL given twice is refused, and copies of HermesIntf without
an address in their names may both take the same radio.

### Frequency calibration for each radio

`--freq-calibration F` (`FREQ_CALIBRATION` in Docker) is how far the radio
reads high: every frequency is divided by F, so over 1 lowers them. It is a
factor (`1.000000468`) or ppm (`+0.5ppm`), and works as CW Skimmer Server's
`FreqCalibration`: a value from a `SkimSrv.ini` can be used as it is. Each radio has its own reference
oscillator, so its own error: a `--freq-calibration` after an `--hpsdr`,
`--ka9q` or `--driver` is that radio's alone, and one before any radio is
the default for those given none.

```
ubersdr-skimmer-linux-x86_64 --call M9PSY --freq-calibration +0.4ppm \
  --hpsdr 192.168.1.50 --mode iq192 --bands 160,80,40,30 \
  --hpsdr 192.168.1.51 --mode iq192 --bands 20,17,15,12 --freq-calibration -1.2ppm
```

The first radio takes the default, +0.4 ppm; the second, -1.2 ppm. The
log and the Config tab (a row for each radio) say which applies. SM7IUN
measures one error for the whole call, all radios together; with several
radios the RBN tab gives each radio's new calibration (its own times
SM7IUN's factor). To tell one radio's error from another's, compare its
spots with RBN's or a beacon's frequency.

It can be changed while the skimmer runs, with no restart: the Config tab's
*Frequency calibration* section shows each source's (each radio's) now and
at the start, and the admin can put a new one in use at once, as a factor or
ppm. It is applied where the IQ comes in, as if the radio itself were
corrected, so every mode (CW, RTTY, JTTY, PSK, FT8, FT4, FT2, WSPR, JS8) and the
spectrum move together, from the next moment on. Started from a config
file, the new value is saved in it; from options or Docker it lasts until
the next start (set `--freq-calibration` / `FREQ_CALIBRATION` to keep it).

SM7IUN's factor is our frequency over that of trusted skimmers, averaged
over the previous day's spots: a positive skew reads high, and the
correction multiplies the calibration by the factor, as SM7IUN's page says
for Skimmer Server.

Reporting to RBN, the RBN tab's **Calibrate** button (the admin's; one for
each radio) puts SM7IUN's correction from the previous day's spots in use
the same way, at once: the calibration in use times SM7IUN's factor. It is
refused if SM7IUN's list is more than 24 hours old, or measured a day the
calibration in use now was not in use all of (so never twice from one
list); the next day's list measures the result. A skew within 0.1 ppm is
shown with a warning: probably not worth it, as that is within the expected
margin of error.

When each calibration was put in use is what tells which list measured it.
Started from a config file, a change while running is saved with the time,
`freq_calibration_since` (`--freq-calibration-since 2026-10-26T00:20:31Z`,
UTC), beside `freq_calibration`. Otherwise the skimmer keeps it in its
cache; a value it has never seen (given anew, or the file edited) counts
from the start. The Config tab shows it.

`AUTO_CALIBRATE: "true"` (`--auto-calibrate`; with radios, after each radio
it calibrates, or before any radio for every radio) does it by itself as each day's list comes in, with
care: never from a list over 24 hours old; only from 100 spots or more and
a skew over 0.1 ppm; only from a list measuring a day the calibration in
use now was in use all of (from its first hour); and 75% of the correction
at a time, at most 1 ppm, so a large error settles over a few days, a step
a day. A first start calibrates by the next list. A calibration changed
while running (by this, Calibrate or the Config tab) is kept over restarts
and updates while the skimmer is started with the same `FREQ_CALIBRATION`
as before. The RBN tab and the log say what each list did, or why not.

### Sharing the IQ with CWSL tools

As [CWSL_Tee](https://github.com/HrochL/CWSL) does, every receiver's IQ is put
in shared memory: always with `--driver`, and with `--hpsdr` when `--cwsl` is
given after it (Windows only). CWSL_File, CWSL_Wave, CWSL_DIGI, Extio_CWSL
(for HDSDR and Winrad), CWSL_Net, CWSL_USBWave and a Skimmer Server running
CWSL_Tee can read it, alongside the skimmer, as they would from Skimmer
Server.

| | |
|---|---|
| Names | the first radio's receivers are `CWSL0Band`, `CWSL1Band`, ...; the second radio's `CWSL0Band2`, ... (the names `CWSL_Tee2.dll`, `CWSL_File2.exe` and `Extio_CWSL2.dll` use); the third's `CWSL0Band3`, ... |
| `--cwsl` | after an `--hpsdr`: share that radio's IQ (off by default; `iq48`, `iq96` or `iq192`). `--cwsl-blocks` or `--cwsl-suffix` after an `--hpsdr` turn it on too |
| `--cwsl-suffix S` | after a `--driver` or `--hpsdr`: that radio's names become `CWSL0BandS`, ... |
| `--cwsl-blocks N` | blocks of 1/93.75 s each memory holds (default 64, as `CWSL_Tee.cfg`'s second line); `0` shares nothing |
| Receivers | as many as the radio has, up to 32 (the most CWSL's tools look for), not CWSL_Tee's 8 |

To record a band with CWSL_File while the skimmer runs, for example:
`CWSL_File 2` records the third receiver (`CWSL2Band`), and `CWSL_File 7030`
records the receiver whose band holds 7030 kHz. For the second radio, use
`CWSL_File2.exe`.

The shared memory exists while the skimmer runs, and is gone when it stops.
If a Skimmer Server with CWSL_Tee already has a radio under the same names,
the skimmer stops and says so; pick another `--cwsl-suffix`.

Skimmer Server's drivers are 32-bit, so the skimmer starts a small 32-bit
helper, `sdr-host`, for each radio. It writes the helper to
`%LOCALAPPDATA%\ubersdr-skimmer\` and runs the driver in it. If Windows
Firewall asks about a network driver such as HermesIntf, the program it
names is `sdr-host-x86-....exe`.

---

### WSPR, built in

WSPR-2 and WSPR-15 are decoded inside the skimmer by WSJT-X's own `wsprd`,
in C++: nothing to install, no program started, nothing written to disk but
its table of hashed calls. Its decodes are WSJT-X's to the bit, checked
against `wsprd` built from WSJT-X's source on hundreds of real and synthetic
periods, its every step as well as its output. And it takes far less CPU,
the same arithmetic done in a cheaper order and many lanes at once (AVX2 on
x86-64, NEON on arm64):

| CPU for 9 WSPR periods | WSJT-X's wsprd | built in |
|---|---:|---:|
| x86-64 (Ryzen 7 5700U) | 22.8 s | 2.2 s |
| Raspberry Pi 5 | 28.6 s | 4.9 s |

About a quarter of a second a 2-minute period and band on a PC, half a second
on a Pi 5. Each WSPR spot also gets the signal's spread, measured as WSJT-X
measures FST4W's (how wide it arrived: what the path did to it), for the
WSPR tab and Analytics, at about 0.7 ms a decode, the decodes unchanged.
`--wsprd PATH` (`WSPRD`) runs a wsprd program instead, and
`--wsprd-args` (`WSPRD_ARGS`) gives wsprd's own flags.

FST4W (FST4W-120 to -1800) likewise: jt9's FST4W decoder in C++, the same
spots as WSJT-X's `jt9 --fst4w` to the character (checked on 86 generated
and real periods; every field of its output to the bit on x86-64, with the
exact spread), with no program started:

| CPU for 9 FST4W periods | WSJT-X's jt9 | built in |
|---|---:|---:|
| x86-64 (Ryzen 7 5700U) | 32.8 s | 4.4 s |
| Raspberry Pi 5 | 56.4 s | 8.5 s |

An FST4W-1800 period takes about 0.5 GB while it decodes (jt9 1.1 GB). Each
band keeps one hash table for all its FST4W modes, kept across restarts, so
a call sent in full on one resolves its hashed (`<CALL> GRID6`) messages on
all of them; such a message carries no power, so its spot takes the call's
last heard on the band, and goes to wsprnet only with one. The spread is
measured a cheaper way by default, within 0.0001 Hz of jt9's
(`--fst4w-spread exact` for jt9's own, `off` for none). `--fst4w-jt9`
(`FST4W_JT9`) runs the `jt9` program instead.

### FT8, FT4 and FT2, built in

FT8 and FT4 are decoded inside the skimmer by jt9's own FT8 and FT4
decoders (WSJT-X 3.2.0-rc1, commit `567ad29ce`) in C++, and FT2 as WSJT-X
improved 3.2.0 decodes it (its FT2 code, on that FT4 decoder): no program started,
one decoder a band on a thread of its own, given each cycle as WSJT-X gives
jt9 it. Run as WSJT-X runs them, every decode, its order, SNR, DT,
frequency and annotation are jt9's, checked against jt9 built from WSJT-X's
source on hundreds of
recorded and generated periods, to the bit on x86-64 Linux and Windows (on
a Pi, FFTW's ARM code rounds differently, and a few FT8 decodes near a
threshold can go the other way; no FT4 or FT2 decode differed). FT2's
reference is improved's FT2 code built on that FT4 decoder. CPU of the
decoding alone, best of three, every decode the same (FT8: 17 periods, FT4:
20, FT2: 25, busy and quiet, recorded and generated; FT2's busy periods are
generated, as no FT2 was heard while recording; the skimmer itself runs
them faster still, below):

| CPU, WSJT-X's jt9 / built in | `fast` | `normal` (default) | `deep` |
|---|---:|---:|---:|
| FT8, x86-64 (Ryzen 7 5700U) | 7.9 / 3.9 s | 24.5 / 9.7 s | 62.8 / 21.8 s |
| FT8, Raspberry Pi 5 | 13.6 / 8.5 s | 46.5 / 21.8 s | 125.2 / 50.4 s |
| FT4, x86-64 (Ryzen 9 3900X) | 0.50 / 0.14 s | 2.08 / 0.72 s | 3.70 / 0.86 s |
| FT4, Raspberry Pi 5 | 0.90 / 0.34 s | 3.97 / 1.90 s | 7.26 / 2.22 s |
| FT2, x86-64 (Ryzen 9 3900X), WSJT-X improved 3.2.0's jt9 | 1.34 / 0.32 s | 2.29 / 0.54 s | 4.22 / 0.70 s |
| FT2, Raspberry Pi 5, WSJT-X improved 3.2.0's jt9 | 2.52 / 0.85 s | 4.29 / 1.48 s | 8.68 / 1.84 s |

Against the `jt9` the container has (WSJT-X improved 3.1.0's, which prints
the same on every cycle), FT4 takes 2.6-2.7x less CPU at `normal` and
4.7-4.9x less at `deep`, and 3.5 MiB a band against jt9's 13-24 MiB.
`--ft8-jt9` (`FT8_JT9`), `--ft4-jt9` (`FT4_JT9`) and `--ft2-jt9`
(`FT2_JT9`) run the `jt9` program instead. FT2's decodes are improved's
FT2 on WSJT-X's FT4 decoder above: improved 3.2.0 changed its FT4
decoder too (an extra a-priori pass, a slightly different front end), so
its `jt9` finds a few decodes more or less and prints some 1 Hz, 0.1 s or
1 dB apart.

### MSK144, meteor scatter on 6 m

`--msk144` (`MSK144` in Docker, or the setup wizard's Decoders step)
decodes MSK144, WSJT-X's meteor-scatter mode, on 6 m's MSK144 dials:
50.260 MHz (IARU Regions 2 and 3) and 50.380 MHz (Region 1), as WSJT-X 3.2
lists them. It is off unless asked for, and needs a receiver that reaches
50 MHz (as 6 m FT8 does: `--six-metres`). Each 15 s cycle is decoded by
WSJT-X 3.2.0-rc1's MSK144 decoder, built in, as `jt9 -k -p 15 -f 1500 -F 200`
decodes a 15 s file: single pings, and at `deep` (the default,
`--msk144-depth`) the averages over 4, 5 and 7 frames. Pings are
self-contained, so a 15 s cycle hears them whatever T/R period the stations
use; a decode is shown at the end of its cycle. It costs little: about 0.26 s
of one core a cycle on a Ryzen 9 3900X.

```
./ubersdr-skimmer --url http://receiver:8080 --bands 6 --six-metres whole --msk144 6 --pskreporter
```

Its decodes go to PSK Reporter (as `MSK144`, as WSJT-X sends them), the
Map, Analytics, `/api/feed`, the all-modes telnet port and `--wsjtx-out`,
never to RBN. Meteor scatter comes in pings minutes or hours apart, so its
tab keeps the last day's decodes (over a restart too), how many came each
quarter hour, and which meteor showers are active: pings come most around a
shower's peak, and in the hours before dawn.

### wsprd on its own

This decoder is also a program of its own, a drop-in for WSJT-X's `wsprd`
(the same options, output and files, byte for byte, plus `-n` and `-F`), for Linux
and Windows: [ubersdr_wsprd](https://github.com/madpsy/ubersdr_wsprd), with
its source. It has the built-in FST4W, FT8, FT4, FT2 and MSK144 decoders as a `jt9`
too, a drop-in for WSJT-X's `jt9` on WAV files. Both also read 32-bit float
`.wav` files, with nothing rounded to 16 bits, and `jt9 --feed` (FT8, FT4
and FT2) decodes a stream of files named on stdin with one decoder kept
running; `jt9 --fast-subtract` gives up WSJT-X's output to the bit, but not
its decodes, for less CPU. `wsprd -F` and `jt9 --fine-freq` (FST4W) measure
each decode's frequency to 0.001 Hz, for Doppler work with GPS-locked
stations. `wsprd -I` and `jt9 --carrier-dir` (FST4W) write each decode's
carrier, its modulation taken off, as a small IQ `.wav`: its Doppler and
spread over the whole transmission. The skimmer needs none of these.

### FT8, FT4, FT2 and WSPR

FT8, FT4, FT2, WSPR and FST4W need nothing installed: WSJT-X's FT8 and
FT4 decoders, WSJT-X improved's FT2, `wsprd` and jt9's FST4W decoder are
built in, the same decodes in memory. FT8, FT4 and FT2 subtract each
decoded signal the faster way (`jt9 --fast-subtract`'s), and every built-in
decoder's FFTs are measured for this machine (`jt9 -w 2`'s; the first start
takes a little longer, the plans then kept with the other FFTW wisdom): the
same decodes as WSJT-X's for 15-35% less CPU on FT8 and 25-30% on FT4, but
not its output to the bit. `--ft8-jt9`, `--ft4-jt9`,
`--ft2-jt9`, `--wsprd PATH` and `--fst4w-jt9` run the programs instead:
WSJT-X's `jt9` (`apt install wsjtx` has it, in `/usr/bin`; on Windows,
WSJT-X's installer puts it in `C:\WSJT\wsjtx\bin`, where it is looked
for), for `--ft2-jt9`
[WSJT-X improved](https://sourceforge.net/projects/wsjt-x-improved/)'s
(WSJT-X's own has no FT2; tested with 3.1.0 improved AL_PLUS on Linux and
Windows). Each band asked for must be among `--bands`; the skimmer will
not start otherwise, nor without the program an option asks for.

```
./ubersdr-skimmer --url http://receiver:8080 --bands 20,40 --ft8 20,40
./ubersdr-skimmer --url http://receiver:8080 --bands all --ft8 all --ft4 20,40 --ft2 20 --ft8-depth deep --pskreporter
./ubersdr-skimmer --url http://receiver:8080 --bands 20,40 --wspr 20,40
./ubersdr-skimmer --url http://receiver:8080 --bands all --wspr --wspr-modes all --wsprnet
./ubersdr-skimmer --url http://receiver:8080 --bands 20,475 --wspr 20,630 --wsprd /opt/wsjtx/bin/wsprd
```

FT8, FT4 and FT2 go to PSK Reporter with `--pskreporter` and, FT8's and
FT4's CQs and roger reports, to RBN with `--rbn`. WSPR and FST4W go to
wsprnet.org with `--wsprnet` and to PSK Reporter with `--pskreporter`, never
to RBN, and only for calls cty.dat knows (the rest are shown, and listed in
Analytics' WSPR section, but not sent). 2200 and 630 m WSPR need their band named in `--bands` (`2200`,
`630`), 22 and 8 m a stream given by its centre (`13.5551`, `40.6812`, in
MHz), and are not among `--wspr all`'s. Every option is below.

The FT8, FT4, FT2 and JS8 dials are a built-in table until you change it:
`--digital-dials` (`digital.dials` in the config file, or the Config tab's
Digital dials, which writes it) replaces the table whole, each dial with its
own depth if wanted, e.g. a DXpedition beside 20 m's usual FT8:
`--digital-dials FT8:14074:deep,FT8:14080:normal,FT4:14080`. A dial no
stream holds, or in no amateur band, is listed there with why it is not
decoded and never stops the skimmer starting.

### JS8

```
./ubersdr-skimmer --url http://receiver:8080 --bands 20,40 --js8 20,40
./ubersdr-skimmer --url http://receiver:8080 --bands all --js8 --pskreporter
```

Each band asked for must be among `--bands` (with no list, every band of
`--bands` with a JS8 dial: 1.842, 3.578, 7.078, 10.130, 14.078, 18.104,
21.078, 24.922, 28.078 and 50.318 MHz), its streams covering the dial and the
3.2 kHz above it. Normal, Fast, Turbo and Slow are decoded at once (not
Ultra), the frames put together into messages as JS8Call puts them together,
and the calls JS8Call would report go to PSK Reporter with `--pskreporter`,
with the grids they gave; never to RBN or telnet. The web page's JS8 tab has
a panel a band: its band activity, a row an audio offset with the text heard
there as it comes (kept 10 minutes after its last frame), beside its
messages, one a line, newest first, the sender marked, with its country and
distance. The decoder takes 3 to 8 s to make at the start and about 54 MB,
shared by every band.

## Every option

<!-- options -->
Every option, as `--help` gives them (generated from the program's own text by `scripts/readme-options.py`).
Windows only: `--driver`, `--cwsl-blocks`, `--cwsl-suffix`, `--cwsl`.

```
usage:
  ubersdr-skimmer --url URL --freq HZ [--call CALL] [options] live, from an UberSDR receiver
  ubersdr-skimmer --driver DLL --bands LIST [--driver DLL --bands LIST ...] [options]
                                                     live, from radios
  ubersdr-skimmer --hpsdr IP --bands LIST [--hpsdr IP --bands LIST ...] [options]
                                                     live, from HPSDR radios
  ubersdr-skimmer --ka9q STATUS --bands LIST [options]
                                                     live, from ka9q-radio's radiod
  ubersdr-skimmer --kiwi HOST --bands LIST [options] live, from a KiwiSDR running
                                                     kiwi-offload (not the stock
                                                     KiwiSDR software)
  ubersdr-skimmer --hl2 IP --bands LIST [options]    live, from a Hermes Lite 2 on
                                                     the kiwi-offload gateware
  ubersdr-skimmer --sdrplay SERIAL --bands LIST [options]  live, from an SDRplay
                                                     RSP
  ubersdr-skimmer --sdrplay-check                    is the SDRplay API working,
                                                     and which RSPs does it see?
  ubersdr-skimmer --airspyhf SERIAL --bands BAND [options]  live, from an
                                                     Airspy HF+
  ubersdr-skimmer --airspyhf-check                   which HF+s are here, and
                                                     can this user open them?
  ubersdr-skimmer --airspy SERIAL --bands BAND [options]  live, from an
                                                     Airspy R2 or Mini
  ubersdr-skimmer --airspy-check                     which R2s and Minis are
                                                     here, and can this user
                                                     open them?
  ubersdr-skimmer --airspy-driver install            Windows: put WinUSB on
                                                     them (as Zadig)
  ubersdr-skimmer --rtlsdr SERIAL --bands BAND [options]  live, from an
                                                     RTL-SDR dongle
  ubersdr-skimmer --rtlsdr-check                     which RTL-SDRs are here,
                                                     and can this user open them?
  ubersdr-skimmer --rtlsdr-driver install            Windows: put WinUSB on
                                                     the RTL-SDRs (as Zadig)
  ubersdr-skimmer --rx888 SERIAL --bands LIST [options]  live, from an
                                                     RX888 MkII
  ubersdr-skimmer --rx888-check                      is the RX888 here, does
                                                     its firmware load, and
                                                     does it stream?
  ubersdr-skimmer --perseus SERIAL --bands BAND [options]  live, from a
                                                     Microtelecom Perseus
  ubersdr-skimmer --perseus-check                    which Perseus are here,
                                                     and does each stream?
  ubersdr-skimmer --input FILE --rate HZ --freq HZ [options]  offline, from raw IQ
  ubersdr-skimmer [--config FILE]                    the settings from a config
                                                     file (no arguments: the default
                                                     one, as --write-config says)

input:
  --url URL          receiver, e.g. http://44.31.241.13:8080. Radios may be
                     given beside it (--hpsdr, --ka9q, --kiwi...), each with
                     bands of its own: the options before the first radio
                     (--bands, --mode, --freq-calibration...) are the
                     receiver's, a radio's those after it
  --password PW      receiver password, if it has one
  --mode MODE        iq48, iq96 (default), iq192, iq384
  --margin DB        reduced-depth stream, 10-60 dB under the noise (default
                     15); 0 asks for the lossless stream
  --insecure         do not verify the receiver's TLS certificate
  --no-gap-fill      put no silence where the receiver's packets went missing.
                     By default lost packets, found by their timestamps, are
                     made up with as much silence, so the decoders keep time
                     (WSPR's periods, FT8's cycles)
  --freq HZ          centre frequency, Hz
  --bands LIST       live: several bands at once, e.g. 40,30,20, or all:
                     160-6 m as CW Skimmer Server skims them (with 60 m,
                     the beacon frequencies and 10 m and 6 m beacon
                     segments), less what the receiver cannot tune (its
                     /api/description range). A band wider than one stream
                     gets two. A number is a centre in kHz: 20,14100 adds a
                     stream at 14.100. Where two streams overlap, each
                     skims the half nearer its centre. 2200 and 630 (2200 m,
                     630 m) are never in all and never skimmed, CW or RTTY:
                     named, a stream each covers the whole band, for its
                     WSPR and FST4W (--wspr) and the RF tab. 10 m and 6 m
                     have two segments each, cw (28.000-28.070,
                     50.000-50.100) and beacons (28.100-28.310,
                     50.400-50.500); a band alone or in all is both, a
                     segment named that one alone, whatever else names
                     the band: all,10:cw is every band, 10 m's CW segment
                     only (one stream fewer at iq192). A stream skims all
                     it covers, a segment not named included. 4, 2 and 70cm
                     (4 m, 2 m, 70 cm) are never in all either, and skimmed
                     where named, on a radio that reaches them (--rtlsdr,
                     --sdrplay, --airspy, --airspyhf but for 70cm, a radiod
                     whose front end does). Each needs a radio, or an RSPduo's
                     tuner, of its own: --rtlsdr A --bands 2 --rtlsdr B
                     --bands 70cm. Their segments: 4:cw and 4:beacons
                     (70.100-70.250, 70.000-70.100); 2:cw, 2:beacons and
                     2:beacons2 (144.000-144.150, 144.275-144.300,
                     144.400-144.490); 70cm:cw and 70cm:beacons
                     (432.000-432.100, 432.300-432.490). An error of 1 ppm
                     is 144 Hz on 2 m and 432 Hz on 70 cm: calibrate
                     (--freq-calibration)
  --centre-streams   centre each band's streams on what they skim. By default
                     an UberSDR's and radiod's start 2 kHz below the band,
                     the rest of their width above it, for RTTY and the
                     digital modes there (an HPSDR radio's or a driver's are
                     centred unless --low-streams follows it: their filters
                     droop at the edges)
  --low-streams      after an --hpsdr or --driver: its streams placed as an
                     UberSDR's are, 2 kHz below each band and the rest above,
                     the bottom of the band near the edge of its passband
  --driver DLL       a radio, through its CW Skimmer Server driver
                     (Qs1rIntf.dll, HermesIntf.dll, ...: the DLL CWSL_Tee.cfg
                     names), as Skimmer Server drives it: one receiver per
                     band of --bands (or the one of --freq), as many as the
                     radio has. --bands, --freq, --mode and the --cwsl
                     options after a --driver are that radio's; --mode is
                     iq48, iq96 or iq192. Repeat it for another radio (no
                     band on two radios), each in a directory of its own with
                     its driver's settings, as one Skimmer Server per radio;
                     radios of other kinds, or an UberSDR receiver (--url),
                     may be given beside it. Two radios on the same driver
                     need a copy of the DLL each; HermesIntf's with its
                     radio's IP address in the name, e.g.
                     HermesIntf_192.168.1.50.dll, or both may take the same
                     radio.
                     As CWSL_Tee, every receiver's IQ is shared for
                     CWSL_File, CWSL_Wave, Extio_CWSL, a Skimmer Server with
                     CWSL_Tee, ...: in CWSL0Band, CWSL1Band, ... for the
                     first radio, CWSL0Band2, ... for the second (as
                     CWSL_Tee2.dll)
  --cwsl-blocks N    each receiver's CWSL memory, in blocks of 1/93.75 s
                     (default 64, as CWSL_Tee.cfg's second line); 0 shares
                     nothing. Before any radio, every radio's
  --cwsl-suffix S    the CWSL names' suffix, CWSL0BandS (default: none for
                     the first radio, its number for the others)
  --hpsdr-discover   list the HPSDR radios that answer a discovery broadcast
                     on this host's networks (IP, MAC, device, protocols,
                     gateware, receivers, state), and exit
  --hpsdr IP         an HPSDR radio on the network (Hermes Lite 2, Hermes,
                     Angelia, Orion, ANAN, Red Pitaya, UberSDR's HPSDR
                     bridge...), by its address, name or MAC (looked up by
                     broadcast, as --hpsdr-discover), driven as CW Skimmer
                     Server's HermesIntf drives it: protocol 1 or 2,
                     whichever it answers (2 if both), one receiver per band
                     of --bands (or the one of --freq), as many as it says it
                     has (too few, 6 m in all goes first, then 10 m is cut,
                     least useful part first). 6 m only where its board
                     samples it (not a Hermes Lite 2), or UberSDR's bridge
                     says its receiver tunes it. --bands, --freq, --mode (iq48, iq96,
                     iq192, iq384) and the --hpsdr options after an --hpsdr
                     are that radio's; repeat it for another radio, with
                     bands of its own (no band on two radios), or one of
                     another kind (--ka9q, --kiwi...), or beside an
                     UberSDR receiver (--url). Not with --input. A receiver
                     to spare (one
                     more than its bands take), with --web: a Radio tab of
                     its own on the page, a WebSDR of it for one page at a
                     time (--radio-password, --no-radio)
  --hpsdr-protocol N the radio's protocol, 1 or 2 (default: as it answers)
  --hpsdr-att DB     its step attenuator, 0-31 dB (default: HermesIntf's
                     AGC on a Hermes, ANAN-10E, Angelia, Orion, Orion2 or
                     Saturn, 1 dB more for each ADC overload, 1 dB less
                     after 10 s without one)
  --cwsl             after an --hpsdr: its IQ shared in CWSL's memories too,
                     as CWSL_Tee beside HermesIntf shares it (and as a
                     --driver's always is), for CWSL_DIGI, CWSL_File,
                     Extio_CWSL, a Skimmer Server with CWSL_Tee, ...; iq48,
                     iq96 or iq192. --cwsl-blocks or --cwsl-suffix after an
                     --hpsdr say it too
  --ka9q STATUS      a ka9q-radio radiod: its status group, as its config's
                     [global] status = says (often hf-status.local),
                     or that group's address. One IQ channel is made on it
                     per band of --bands (or the one of --freq), beside the
                     channels it has, and closed as the skimmer stops (or
                     10 s after it dies); bands beyond its front end are
                     left out. On this host by default, whatever radiod's
                     ttl. --bands, --freq, --mode (iq48, iq96, iq192,
                     iq384) and the --ka9q options after a --ka9q are that
                     radiod's; repeat it for another, or give a radio of
                     another kind beside it (--hpsdr, --kiwi...), or put it
                     beside an UberSDR receiver (--url). Not with --input
  --ka9q-iface IF    the interface radiod is reached on, a name (Linux) or
                     its address, for a radiod on another host (its ttl
                     above 0)
  --ka9q-data NAME   the channels' data group (default: one of this run's
                     own, skimmer-XXXXXXXX-pcm.local)
  --ka9q-encoding E  f32 (default) or s16
  --ka9q-agc on|off  radiod's AGC on each channel (default on, as its iq
                     preset runs it)
  --ka9q-gain DB     a fixed gain instead, -100 to 100 dB; the AGC off
  --ka9q-agc-hang S  the AGC's hang time, s (default: the preset's, 1.1)
  --ka9q-agc-recovery DB
                     how fast it brings the gain back, dB/s (default: the
                     preset's, 20)
  --ka9q-headroom DB how far under full scale it keeps the peaks, dB
                     (default: radiod's)
  --ka9q-agc-threshold DB
                     its threshold, dB (default: radiod's)
  --kiwi HOST        a KiwiSDR running kiwi-offload, which replaces the
                     KiwiSDR's stock firmware and software
                     (https://github.com/madpsy/kiwi-offload/), or a FlyDog
                     SDR running it (to 62.5 MHz: 6 m too): a KiwiSDR
                     on its stock software cannot be used. By its kbridge's
                     address (HOST, or HOST:PORT; port 9073), e.g.
                     kiwisdr.local. One of its wideband receivers per band of
                     --bands, each slice as wide as the band in this station's
                     IARU region (--kiwi-width, --kiwi-region; 10 m its
                     28.000-28.310, CW, digital and beacons: the band is wider
                     than a slice), or the one of --freq (as wide as --mode).
                     Each is resampled to a multiple of 12 kHz for the
                     decoders; its clock is the Kiwi's GPS-measured one. At
                     start the plan is checked against what the Kiwi says its
                     links carry: not fitting, it says what would. kbridge
                     serves one program at a time (krec, the HPSDR bridge or
                     this). --bands, --freq and the --kiwi options after a
                     --kiwi are that Kiwi's; repeat it for another, with bands
                     of its own. A receiver to spare, with --web: a Radio tab
                     of its own (--radio-password, --no-radio). Radios of
                     other kinds may be given beside it (--hpsdr, --ka9q...),
                     or it beside an UberSDR receiver (--url). Not with
                     --input
  --kiwi-bits N      bits per sample on the Kiwi's links, 8, 10, 12 (default)
                     or 14: more is more dynamic range in each slice, and
                     more of the links (14: 17% more than 12)
  --kiwi-width W     band (default): each slice the whole band; skimmed: only
                     what is decoded there (CW, the digital dials), less of
                     the links
  --kiwi-region R    the IARU region whose band edges the slices take, 1, 2
                     or 3; auto (default) by --locator, else each band at its
                     widest in any
  --kiwi-data D      how the Kiwi's stream comes: udp (default), or tcp, on
                     the connection to kbridge, through a tunnel or a network
                     that carries no UDP
  --hl2 IP           a Hermes Lite 2 running hermeslite2's kiwi-offload
                     gateware (https://github.com/madpsy/hermeslite2/,
                     hl2b5up_ko.rbf: 15 receivers; on the stock gateware, use
                     --hpsdr), driven by this program itself, no relay: IP, or
                     IP:PORT (1024). One of its receivers per band of --bands
                     (to 38.4 MHz), each as wide as what is skimmed there
                     (CW, the digital dials; 10 m to 28.305 MHz), at 16 bits,
                     or the one of --freq (as wide as --mode). Its LNA is set
                     by its own AGC, from the ADC's peaks and clipping, its
                     changes taken back out of the samples (--hl2-lna for a
                     fixed gain). It streams while this program runs, and
                     stops some 4 s after it goes. --bands, --freq and the
                     --hl2 options after it are that radio's. A receiver to
                     spare, with --web: a Radio tab (--radio-password,
                     --no-radio). Radios of other kinds may be given beside
                     it, or it beside an UberSDR receiver (--url). Not with
                     --input
  --hl2-lna DB       its LNA at a fixed gain, -12 to 48 dB: no AGC
  --hl2-ref-in R     its ADC clock's reference: crystal (default), 10m (10
                     MHz on CL1, a GPSDO's) or 76.8m (another HL2's CL2 on
                     CL1). Each switch is checked by the ADC's rate against
                     this host's clock; one that does not hold goes back to
                     the crystal and is tried again after a minute, doubling
                     to 30
  --hl2-ref-out O    its CL2 output: off (default), 10m or 76.8m (to another
                     HL2's CL1), from its clock
  --hl2-ref-keep     leave its clock chip as it is when this program stops
                     (by default: back to the crystal, CL2 off). Left on
                     CL1's reference, nothing watches it: if the reference
                     goes, the HL2 drops to a 69.6 MHz clock until it is
                     powered off and on
  --hl2-filter F     an N2ADR filter board's relays, if one is fitted: auto
                     (default: from the bands skimmed, the high-pass filter
                     when nothing below 80 m is, and the lowest low-pass
                     filter that passes the highest band), none (all
                     bypassed), hpf (the high-pass filter: cuts medium wave
                     and 160 m), lpf160, lpf80, lpf60, lpf30, lpf17, lpf12
                     (a low-pass filter: cuts above that band), a band (160m
                     to 10m: its usual setting) or 0-0x7f, joined by +. With
                     no board there it says so and carries on
  --sdrplay RSP      an SDRplay RSP (RSP1, RSP1A, RSP1B, RSP2, RSPduo, RSPdx,
                     RSPdx-R2), through the SDRplay API installed on this
                     computer: SDRplay's own (3.15 or newer) or OpenRSP's
                     (openrsp.dev; the Docker image has it). RSP: its serial
                     (--sdrplay-check lists them), or any for the only one
                     there is; an RSPduo's tuner as SERIAL:1 or SERIAL:2 (both
                     named, its dual-tuner mode). Its bands of --bands are
                     skimmed from one window of it: one band at 14 bits (low
                     IF, 1.4 MHz), bands within 4.8 MHz at 14 bits, or within
                     6.5 MHz at 12 bits (never 10 or 8); bands that fit none
                     are refused, saying the groups that do (160+80+60 m,
                     80+60+40 m, 40+30 m, 30+20 m, 20+17 m, 17+15 m, 15+12 m,
                     12+10 m at 14 bits; 160-40 m, 60-30 m at 12). In
                     dual-tuner mode each tuner skims one band. Its gain:
                     --sdrplay-gain. --bands, --freq and the --sdrplay
                     options after it are that radio's. A Radio tab within its
                     window, with --web (--radio-password, --no-radio). Not
                     with --input
  --sdrplay-antenna A  its antenna input: A, B or hiz on an RSP2; A or hiz on
                     an RSPduo's tuner 1 (A is its 50 ohm input; tuner 2 has
                     A only); A, B or C on an RSPdx. Default A
  --sdrplay-gain G   agc (default): the skimmer's AGC, the IF gain first, the
                     LNA stepped down when that is not enough and back after
                     10 quiet minutes; agc:LNA to start its LNA at that state
                     (and keep it no lower); or
                     GR:LNA, both fixed (IF gain reduction 20-59 dB, LNA state
                     0-27). Its gain changes are taken back out of the samples
  --no-sdrplay-notches  its FM and DAB notch filters off (on by default)
  --sdrplay-check    check, step by step, that the SDRplay API works: the RSPs
                     on USB, the API's library and version, its service, the
                     RSPs it lists, and 2 s of each one's samples; each step
                     that fails says what to do. Then exits
  --airspyhf HF      an Airspy HF+ (HF+ Dual Port, HF+ Discovery), through the
                     libairspyhf built into this program (no driver to
                     install; on Windows it needs WinUSB, which Windows
                     usually puts on it itself). HF: its serial, 16 hex
                     digits (--airspyhf-check lists them), or any for the only
                     one there is. Its band of --bands is skimmed from one
                     stream of it: firmware R6 gives 1475 kS/s, of which 1180
                     kHz is used, older firmware 912 kS/s (730 kHz): one band
                     each HF+. Its HF input takes in to 31 MHz, its VHF
                     input 60-260 MHz (4 m or 2 m; no 6 m, no 70 cm): the
                     band chooses the input. Its gain: --airspyhf-gain.
                     --bands, --freq and --airspyhf-gain after it are that
                     radio's. A Radio tab within its stream, with --web
                     (--radio-password, --no-radio). Not with --input
  --airspyhf-gain G  agc (default): its own AGC; agc:low, its AGC at its low
                     threshold (for a quiet antenna); or ATT, its attenuator
                     fixed (0-48 dB, in 6 dB steps) and the AGC off. Each
                     +preamp for its LNA (agc+preamp, 12+preamp): for a short
                     or quiet antenna; off by default
  --airspyhf-check   check, step by step, that the HF+s work: on USB, the
                     library's list (whether this user may open each), each
                     one's firmware and rates, and 2 s of each one's samples;
                     each step that fails says what to do. Then exits
  --airspy SERIAL    an Airspy R2 or Mini, through Airspy's libairspy built into
                     this program (no driver to install; on Windows it needs
                     WinUSB: --airspy-driver). SERIAL: its 16 hex digits
                     (--airspy-check lists them), or any for the only one
                     there is. It tunes from 24 MHz: 12 m, 10 m, 6 m, 4 m, 2 m
                     and 70 cm. Its band of --bands is skimmed from one stream
                     of it, at the slower of its rates (an R2's 2.5 MS/s, a
                     Mini's 3; 2 MHz used, or more): one band each radio. Its
                     gain: --airspy-gain. --bands, --freq, --airspy-gain and
                     --airspy-bias-tee after it are that radio's. A Radio tab
                     within its stream, with --web (--radio-password,
                     --no-radio). Not with --input. Not tried on a real one
                     yet: please send what --airspy-check says
  --airspy-gain G    agc (default): the skimmer's AGC, as an RTL-SDR's
                     (--rtlsdr-gain), over the library's 22 gain steps; or
                     STEP, one of them fixed (0-21, 21 the most). Either with
                     +linearity (each step's gain mostly after the first
                     amplifier: for strong signals) or +sensitivity (mostly
                     in it: for weak ones), e.g. agc+linearity, 14+sensitivity;
                     neither: linearity to 6 m, sensitivity from 4 m up
  --airspy-bias-tee  4.5 V on its antenna input, for an active antenna or a
                     preamp; off by default
  --airspy-check     check, step by step, that the R2s and Minis work: on USB
                     (on Windows, WinUSB on it), the library's list (whether
                     this user may open each), each one's firmware and rates,
                     and 2 s of each one's samples; each step that fails says
                     what to do. Then exits
  --airspy-driver install|remove|status
                     Windows: put Windows' own WinUSB driver on each R2 and
                     Mini, take it off again, or say whether it is there, as
                     --rtlsdr-driver does for RTL-SDRs. Then exits (3: Windows
                     wants a restart)
  --rtlsdr SERIAL    an RTL-SDR dongle, through RTL-SDR Blog's librtlsdr built
                     into this program (no driver to install; on Windows it
                     needs WinUSB: --rtlsdr-driver). SERIAL: as the dongle
                     says it (--rtlsdr-check lists them; an RTL-SDR Blog V4's
                     is 00000001 unless changed), or any for the only one
                     there is. HF: the RTL-SDR Blog V4 and V4L through their
                     upconverter; a V3 and other R820T dongles by direct
                     sampling (below 24 MHz, no gain control). Those take 6 m,
                     4 m, 2 m and 70 cm too; one with an older tuner, what it
                     reaches (an E4000 4 m, 2 m and 70 cm; an FC0012 or FC0013
                     12 m up; an FC2580 no band here): --rtlsdr-check says. Its
                     band of --bands is skimmed from one 2.4 MS/s stream of it
                     (1.92 MHz used): one band each dongle. Its ADC is 8 bits.
                     Its gain: --rtlsdr-gain. --bands, --freq, --rtlsdr-gain and
                     --rtlsdr-bias-tee after it are that radio's. A Radio tab
                     within its stream, with --web (--radio-password,
                     --no-radio). Not with --input
  --rtlsdr-gain G    agc (default): the skimmer's AGC, which raises the
                     tuner's gain only while that lowers the noise floor's
                     share of what it hears (stopping where the antenna's
                     noise comes through), keeps the loudest signals 6 dB
                     under full scale, and takes each change back out of the
                     samples; or DB, the tuner's gain fixed (0-50, its nearest
                     step)
  --rtlsdr-bias-tee  4.5 V on its antenna input, for an active antenna or a
                     preamp (RTL-SDR Blog V3, V4); off by default
  --rtlsdr-check     check, step by step, that the RTL-SDRs work: on USB (on
                     Windows, WinUSB on it), the library's list (whether this
                     user may open each), each one's tuner, and 2 s of each
                     one's samples; each step that fails says what to do.
                     Then exits
  --rtlsdr-driver install|remove|status
                     Windows: put Windows' own WinUSB driver on each RTL-SDR
                     (its interface 0, as Zadig does), take it off again, or
                     say whether it is there. The package is an INF of ours
                     and a catalog signed on this PC with a certificate made
                     for it, whose private key is deleted at once. Needs an
                     administrator: run as anyone else, Windows asks. RTL-SDRs
                     plugged in now get it (over any driver they have), others
                     when plugged in. Then exits (3: Windows wants a restart)
  --rx888 SERIAL     an RX888 MkII, on the libusb built into this program,
                     its FX3 firmware built in too and loaded whenever it is
                     found in its bootloader (powered up, replugged). SERIAL:
                     as the radio says it once its firmware runs
                     (--rx888-check lists them), or any for the only one
                     there is. Its 16-bit ADC samples the HF input directly:
                     every band of --bands from the one stream, 0-30.4 MHz at
                     64.8 MS/s (160 m to 10 m), or to 60.9 MHz at 129.6 (and
                     6 m: twice the USB, CPU and heat). USB 3 needed (USB 2
                     carries 16.2 MS/s alone). --bands, --freq and the
                     --rx888-* options after it are that radio's; its
                     --freq-calibration corrects its clock itself (the
                     Si5351 set for its crystal's true frequency). A Radio
                     tab anywhere in its range, with --web (--radio-password,
                     --no-radio). Not with --input
  --rx888-rate MS/s  64.8 (default), 129.6 (with 6 m), 16.2 or 8.1
  --rx888-gain G     agc (default): the AGC, holding the ADC's level between
                     -26 and -15 dBFS by the VGA (once a second, to -20.5 at
                     once when it leaves them), each change taken back out of
                     the samples; or DB, the VGA's gain fixed (-25 to 34)
  --rx888-attenuation DB
                     its attenuator, 0-31.5 dB (default 0; the AGC never
                     moves it)
  --rx888-bias-tee   power on its HF input, for an active antenna
  --rx888-dither     the ADC's dither on (off by default)
  --rx888-no-randomiser
                     the ADC's output randomiser off (on by default: it
                     costs nothing and keeps the ADC's digital noise off the
                     bands)
  --rx888-firmware FILE
                     an FX3 image of one's own instead of the one built in
  --rx888-check [S]  check, step by step, that the RX888 works: on USB, its
                     firmware (loaded if need be), the radio opened (its
                     clock locked), then S seconds (default 2) of its samples
                     (the rate measured, drops, level, the AGC). Then exits
  --rx888-driver install|remove|status
                     Windows: put Windows' own WinUSB driver on each RX888
                     (in its bootloader and with its firmware running: two
                     USB identities), take it off again, or say whether it is
                     there, as --rtlsdr-driver does for RTL-SDRs. Needs an
                     administrator: run as anyone else, Windows asks. Then
                     exits (3: Windows wants a restart)
  --perseus SERIAL   a Microtelecom Perseus, on the libusb built into this
                     program, its firmware and FPGA configurations built in
                     too and loaded as needed (no driver to install; on
                     Windows it needs WinUSB: --perseus-driver). SERIAL: its
                     number (1234 or 01234; --perseus-check lists them), or
                     any for the only one there is. Its band of --bands is
                     skimmed from one stream of it, 2 MS/s at most (1600 kHz
                     used), 10 kHz to 40 MHz (no 6 m), its preselector set
                     for the band: one band each Perseus. --bands, --freq and
                     the --perseus-* options after it are that radio's. A
                     Radio tab within its stream, with --web
                     (--radio-password, --no-radio). Not with --input
  --perseus-gain G   agc (default): the skimmer's AGC, which moves its
                     attenuator, 10 dB a step: up at once when its stream
                     nears full scale, down after a minute well under, each
                     change taken back out of the samples; or 0, 10, 20 or
                     30, its attenuator fixed (dB). Each +preamp for the
                     ADC's preamplifier (agc+preamp, 0+preamp): for a quiet
                     antenna; off by default
  --perseus-rate R   auto (default): 2000 kS/s with the AGC (which then hears
                     the strong signals beside the band too), with a fixed
                     gain the slowest that holds the band; or 125, 250, 500,
                     1000, 1600 or 2000 (kS/s)
  --perseus-dither   the ADC's dither on (off by default)
  --perseus-wideband its preselector bypassed (by default the filter its band
                     lies in; bands in two filters bypass it by themselves)
  --perseus-check    check, step by step, that the Perseus work: on USB, the
                     firmware (loaded if need be), each one's number, and 2 s
                     of each one's samples; each step that fails says what to
                     do. Then exits
  --perseus-driver install|remove|status
                     Windows: put Windows' own WinUSB driver on each Perseus,
                     take it off again, or say whether it is there, as
                     --rtlsdr-driver does for RTL-SDRs. Programs that use
                     Microtelecom's own driver do not find the Perseus until
                     it is taken off. Needs an administrator: run as anyone
                     else, Windows asks. Then exits (3: Windows wants a
                     restart)
  --input FILE       raw interleaved IQ ('-' for stdin); FILE,FILE,... (with
                     --freq HZ,HZ,...) the receivers of one radio, recorded
                     together (--record's FILE-KHZ files), read side by side
  --format F         cf32 (default) or cs16, for --input
  --rate HZ          sample rate, for --input
  --record FILE      also write the live IQ to FILE as cf32
  --duration S       stop after S seconds of IQ

spots:
  --call CALL        your callsign; spots are sent as CALL-#. Live, the
                     receiver's own skimmer call (cw_skimmer_callsign in its
                     /api/description, else its callsign) by default
  --validation V     relaxed, normal (default) or strict
  --no-de            CQ spots only; no DE spots
  --no-heard         no spots of calls heard outside CQ or DE (callers, the
                     other side of a QSO), which go out with the type blank
  --squelch DB       minimum SNR to spot (default 0)
  --respot MIN       spot the same station again only after MIN minutes,
                     unless it moves 1 kHz or more (default 10, as CW
                     Skimmer Server)
  --spot-hold MIN    never send a call again in the same mode within 1 kHz
                     for MIN minutes, whatever spotted it (two streams on one
                     signal), unless as a CQ after a DE or blank spot, or a
                     DE after a blank one; 0 for no hold (default 5)
  --self-spotting    spot this station's own call (--call, --rbn-call,
                     --psk-call, --wsprnet-call; MM3NDH/P and EA8/MM3NDH
                     too). Off by default: it is never spotted, in any mode,
                     anywhere (telnet, RBN, PSK Reporter, wsprnet, the page,
                     MQTT, the spot stream, --wsjtx-out), since a station
                     hears itself transmit, strongly and on its harmonics
  --bad-calls [FILE] never spot a call in FILE (default BadCalls.txt), in
                     any mode or anywhere: telnet, RBN, PSK Reporter,
                     WSPRnet, the web page, MQTT and the rest, with --rbn or
                     without. One call a line, matched whole; * stands for
                     any characters or none, ? for any one (DL1ABC*, T2?).
                     Yours as the reference files are (--cty and the rest):
                     checked line by line, read again when it changes; one
                     not there yet holds none until it is. Without it, one
                     uploaded on the web page is used
  --freq-calibration F
                     how far the radio reads high: every spot's frequency is
                     divided by F (default 1), so over 1 lowers them. F is a
                     factor (1.000000468) or ppm (+0.5ppm, the same), as
                     Skimmer Server's FreqCalibration: to take SM7IUN's
                     suggestion (sm7iun.se, the web page's RBN tab), multiply
                     this by its correction factor (our frequency over the
                     reference's); it shows from the second day on. After an --hpsdr,
                     --ka9q or --driver: that radio's alone, the one before
                     any radio the others'. It can be changed while running,
                     every mode at once: the Config tab, or the RBN tab's
                     Calibrate (SM7IUN's, once a list)
  --freq-calibration-since TIME
                     the --freq-calibration given has been in use since TIME
                     (UTC, 2026-10-26T00:20:31Z): which of SM7IUN's lists
                     measured it. Saved beside it in the config file when the
                     calibration changes while running; without it, the time
                     the skimmer last saw it change, or long before if it
                     never did. After a radio: that radio's
  --auto-calibrate   with --rbn, calibrate by SM7IUN's skew each day as its
                     list comes in, as the RBN tab's Calibrate does: never
                     from a list over 24 hours old; only from 100 spots or
                     more, a skew over 0.1 ppm (within it is the margin of
                     error), a list measuring a day the calibration now in
                     use was in use all of (from its first hour on); 75% of
                     the correction a day, at most 1 ppm. With radios: after
                     a radio, that radio's (any number of them); before any
                     radio, every radio's. SM7IUN's skew is the call's, every
                     radio together: give it to those that share the error
  --six-metres M     6 m in --bands: cw (50.000-50.100 alone, one stream
                     at iq192 or iq384, as 6:cw in --bands), whole
                     (50.400-50.500 too, as Skimmer Server: two streams at
                     iq192 or iq384) or off. 6:cw or 6:beacons in --bands
                     choose over cw and whole; off leaves 6 m out still.
                     By default whole,
                     where the receiver tunes it (an HPSDR radio as its
                     board says, a FlyDog SDR's kbridge, never a KiwiSDR's
                     nor a --driver's); cw or whole takes it on a --driver
                     too. After an --hpsdr, --ka9q, --kiwi or --driver:
                     that radio's alone, the one before any radio the others'
  --all-bands        skim the whole window, CW sub-band or not (2200 m and
                     630 m still never)
  --cw-segments T    your own CW segments in place of the skimmer's, each
                     BAND:LO-HI in kHz, 10, 6, 4, 2 m and 70 cm naming the
                     segment (BAND:PART:LO-HI, PART cw or beacons, or 2 m's
                     beacons2), comma-separated:
                     "160:1800-2000,40:7000-7125,10:cw:28000-28100". Bands
                     not named keep theirs. Anywhere within the band's edges
                     (in any IARU region), at least 1 kHz, a band's
                     segments touching at most; the digital windows inside
                     stay unskimmed (but with --skim-digital). Wider can take
                     more streams, and a radio's streams or slices may not
                     reach it all: said at start, and on the Config tab's CW
                     segments. defaults (the default): the skimmer's own
  --max-tracks N     stations each stream can read at once, 128-2048
                     (default 256 per 96 kHz of stream: 128 at iq48, 1024 at
                     iq384); a signal found with every track taken is not
                     read, and the log says so
  --no-cw            skim no CW: no CW signal is tracked or read, so no CW
                     spot is made (telnet, RBN, PSK Reporter, the web page).
                     The streams still run for everything else: RTTY, JTTY,
                     FT, WSPR and JS8, the spectrum, the RF tab and
                     listening. Saves the CPU CW reading takes
  --cw BANDS         CW on these bands only (20,40 or all; default all),
                     each one among --bands, or no start. The other bands'
                     streams run as with --no-cw: no CW tracked or read
                     there, RTTY, JTTY, FT, WSPR and JS8 as always
  --cw-nn on|off     the CW neural network, on by default: each track's audio
                     read again by a small network built into the program,
                     its text one more reading of the track beside the
                     decoder's own two, so a call is spotted from whichever
                     reads it best (weak and fading signals, hand keying).
                     About a thousandth of a core for each signal read. off:
                     the decoder's own readings only
  --skim-digital     skim the digital modes' windows too (FT8, FT4, FT2, WSPR
                     and JS8: each dial frequency and 3 kHz above it), which
                     are left out by default: a CW decoder reads only busts
                     there
  --no-noise-filter  track signals in speech, data and noise too. By
                     default, spans of a CW segment found to be speech, data
                     or noise (SSB, a data mode, a swept carrier) start no
                     tracks on signals there that are not CW, and end those
                     that are not keyed, have no steady carrier and read no
                     callsign; the web page shows the spans
  --no-rtty-filter   track signals on RTTY too. By default two-tone FSK (the
                     170, 200, 425, 450 and 850 Hz shifts) is found anywhere
                     in the window but the digital modes' windows, and held
                     for 20 s at least: no track
                     starts on it or its sidebands, and those there end; the
                     web page shows it with its shift
  --no-rtty          decode no RTTY. By default every 45.45 baud, 170 Hz
                     signal the RTTY filter finds is decoded, from a few
                     seconds before it was found, and its text shown live on
                     the web page's RTTY tab; its calls are spotted as CW's
                     are (validation, squelch, respotting), within the
                     RTTY segments (each band's edges, or --rtty-segments)
                     less the digital windows: at the mark, as
                     RTTY Skimmer Server on the telnet port after CW's, to
                     RBN as its RTTY secondary and to PSK Reporter as RTTY.
                     Off with --no-rtty-filter too
  --rtty BANDS       RTTY on these bands only (20,40 or all; default all),
                     each one among --bands, or no start. The other bands'
                     streams decode none, as with --no-rtty; their RTTY
                     filter still keeps CW tracks off RTTY
  --rtty-segments T  where RTTY is spotted, your own in place of the
                     skimmer's (each band's edges), each BAND:LO-HI in kHz,
                     comma-separated: "20:14080-14100,40:7040-7100". Bands
                     not named keep theirs. Anywhere within the band's edges
                     (in any IARU region), at least 1 kHz; the digital
                     windows inside are never spotted. RTTY is still decoded
                     wherever a stream holds it (the RTTY tab shows it); its
                     spots, and the RTTY ranges RBN is given, keep to the
                     segments. The CW segments place the streams: a range
                     they do not reach is said at start, and on the Config
                     tab's RTTY segments. defaults (the default): the
                     skimmer's own
  --max-rtty N       RTTY signals each band decodes at once, 1-1000 (default
                     100), shared by its streams; past it, new ones go
                     undecoded (logged, and the web page's RTTY bar full)
  --tens-hz          RTTY spots' frequencies to 10 Hz (14083.45), as RTTY
                     Skimmer Server's TensHz: on the RTTY and all-modes
                     telnet ports and to RBN, which keeps the digit. By
                     default 100 Hz (14083.5), as RTTY Skimmer Server's;
                     CW's are always 100 Hz
  --no-jtty          decode no JTTY. By default WSJT-X 3.2's JTTY is decoded
                     on its dials (7.090, 14.090, 21.090, 28.090 MHz) wherever
                     a stream covers one (streams take a dial in where that
                     costs no more of them) and shown live on the web page's
                     JTTY tab; CQ/DE callers spotted on the telnet port two
                     after --telnet's and to PSK Reporter, never RBN
  --jtty BANDS       JTTY on these bands' dials only (40,20,15,10 or all;
                     default all)
  --psk31 [BANDS]    decode PSK31 on these bands (40,20; all; none); with no
                     list, on every band skimmed that has a PSK segment.
                     Not given, the same, but only where the bands' streams
                     reach already: with it given, they take its PSK
                     segments in, more of them if need be. "none" turns it
                     off. Every signal in the band's PSK segments is read at
                     once and shown live on the web page's PSK tab; stations
                     calling CQ or signing DE are spotted on the all-modes
                     telnet port (three after --telnet's), to PSK Reporter
                     and, but for QPSK31, to RBN (--rbn-modes)
  --psk63 [BANDS]    PSK63, the same
  --psk125 [BANDS]   PSK125, the same
  --qpsk31 [BANDS]   QPSK31, the same, on either sideband
  --psk-segments T   where PSK is looked for, your own in place of the
                     skimmer's (kHz: 160: 1838-1843, 80: 3580-3615,
                     40: 7040-7074 and 7077-7125, 30: 10140-10150,
                     20: 14070-14074 and 14077-14125, 17: 18100-18109,
                     15: 21070-21074 and 21077-21148, 12: 24920-24929,
                     10: 28070-28074 and 28077-28189, 6: 50290-50300), each
                     BAND:LO-HI, comma-separated:
                     "20:14070-14080,40:7040-7044,40:7070-7074". A band
                     named has only the ranges given; the others keep
                     theirs. For all four modes. Within the band's edges (in
                     any IARU region), at least 1 kHz each. defaults (the
                     default): the skimmer's own
  --max-psk N        PSK signals each band decodes at once, 1-1000 (default
                     50), shared by its streams; past it, new ones wait for
                     one to end
  --digital-dials T  the FT8, FT4, FT2, JS8 and MSK144 dials, all of them, in place
                     of the built-in ones: MODE:KHZ or MODE:KHZ:DEPTH,
                     comma-separated (FT8:14074:deep,FT8:14080:normal,
                     FT4:14080,JS8:7078); "defaults" the built-in table,
                     "none" no dials. A mode with no entries has no dials.
                     DEPTH (fast, normal, deep) is that dial's, else its
                     mode's (--ft8-depth); JS8 takes none. Which bands are
                     decoded is still --ft8's, --ft4's, --ft2's, --msk144's
                     and --js8's;
                     a dial no stream holds, or in no amateur band, is left
                     out, said, never a reason not to start. WSPR's dials
                     stay fixed
  --ft8 [BANDS]      decode FT8 on these bands' FT8 dials (20,40 or all;
                     default none) with WSJT-X's FT8 decoder built in (or
                     the jt9 program, --ft8-jt9); each must be
                     among --bands, or no start; one beyond the receiver's
                     range is left out, said, as --bands leaves it out (6 m
                     on a receiver that stops at 30 MHz). all is every
                     dial of 6 m and below, and 4 m's, 2 m's and 70 cm's
                     where --bands names them. With no list,
                     every band of --bands with an FT8 dial (one its
                     streams still miss left out, said). Each band's
                     streams cover its dial and 0-3.2 kHz above it,
                     whatever that costs. Every sender heard goes to PSK
                     Reporter (--pskreporter), CQs and roger reports to
                     RBN (--rbn) as RBN Aggregator sends WSJT-X's, and each
                     band's latest cycle to the web page's FT8 tab
  --ft8-depth D      the decoding depth: fast, normal (default) or deep
  --ft8-threads N    FT8 decodes at once, every dial's together (1-64;
                     default half the cores, at least 2, at most 4); a cycle
                     waits its turn, dropped if not decoded in two cycles.
                     Built in only
  --ft8-nn MODEL     a neural soft demodulator, also tried on each FT8
                     candidate WSJT-X's own metrics fail, and implausible OSD
                     and a-priori decodes dropped: about 9% more decodes for
                     about 1.7x the FT8 CPU. MODEL: on (the default: the
                     built-in model), off, or an .onnx file. ONNX Runtime is
                     built in: nothing to install. Built-in FT8 decoder only
  --ft8-nn-level N   with --ft8-nn: 1 (default) or 2, how hard the network
                     tries on each candidate (2: about 1% more decodes for
                     about 2.4x the FT8 CPU)
  --ft8-jt9          FT8 by the jt9 program (--jt9), one running a dial, not
                     the built-in decoder (the default: jt9's decodes, on a
                     thread a dial, no program or shared memory)
  --ft4 [BANDS]      decode FT4 (7.5 s cycles) on these bands' FT4 dials, as
                     --ft8 does FT8, with WSJT-X's FT4 decoder built in (or
                     the jt9 program, --ft4-jt9), to PSK Reporter, RBN and an
                     FT4 tab
  --ft4-depth D      as --ft8-depth, for FT4
  --ft4-threads N    as --ft8-threads, for FT4
  --ft4-jt9          FT4 by the jt9 program (--jt9), as --ft8-jt9 for FT8
  --ft2 [BANDS]      decode FT2 (3.75 s cycles) on these bands' FT2 dials, as
                     --ft8 does FT8, with WSJT-X improved's FT2 decoder built
                     in (or the jt9 program, --ft2-jt9), to PSK Reporter and
                     an FT2 tab; never to RBN, as RBN Aggregator takes no FT2
  --ft2-depth D      as --ft8-depth, for FT2
  --ft2-threads N    as --ft8-threads, for FT2
  --ft2-jt9          FT2 by the jt9 program (--jt9), as --ft8-jt9 for FT8;
                     it must be WSJT-X improved's (WSJT-X's own has no FT2)
  --msk144 [BANDS]   decode MSK144, the meteor-scatter mode (15 s cycles), on
                     these bands' MSK144 dials (6 m: 50.260 and 50.380 MHz;
                     4 m: 70.230; 2 m: 144.150 and 144.360; 70 cm: 432.360;
                     6 or all; default none; with no list, those skimmed),
                     as --ft8 does FT8, with WSJT-X's MSK144 decoder built
                     in (jt9 -k, 1500 Hz +-200), to PSK Reporter and an
                     MSK144 tab; never to RBN. 6 m needs a receiver that
                     reaches it (--six-metres)
  --msk144-depth D   fast (single pings only), normal or deep (default deep:
                     also averages over 4, 5 and 7 frames)
  --msk144-threads N as --ft8-threads, for MSK144
  --js8 [BANDS]      decode JS8 (Normal, Fast, Turbo and Slow at once) on
                     these bands' JS8 dials (1.842, 3.578, 7.078, 10.130,
                     14.078 MHz and up; 20,40 or all; default none; with no
                     list, every band of --bands with a JS8 dial), each
                     band's streams covering its dial and 0-3.2 kHz above it.
                     Frames are put together into messages, and the calls
                     heard go to PSK Reporter (--pskreporter) with their
                     grids; the web page's JS8 tab shows each band's
                     activity and messages. Never to RBN or telnet
  --wspr [BANDS]     decode WSPR and FST4W on these bands' WSPR dials (20,40,
                     80eu, all: every dial but 22 and 8 m's, by name only,
                     and 4 m's, 2 m's and 70 cm's where --bands names them;
                     default none; with no list, every band of
                     --bands with a WSPR dial). 80 is 80 m's dials both,
                     60 60 m's, the second (80eu, 60eu) when the band's
                     streams hold it, else left out, said. Each whole
                     transmission period cut by the clock and decoded by
                     WSJT-X's decoders built in: wsprd's (or --wsprd), and
                     jt9's FST4W (or --fst4w-jt9); each band's streams
                     cover its dial and
                     0-2.4 kHz above it (22 and 8 m: give a stream's centre
                     in --bands, e.g. 13.5551 or 40.6812, in MHz). Spots to
                     the web page's WSPR tab, PSK
                     Reporter (with a locator), and wsprnet.org with
                     --wsprnet
  --wspr-modes M     the modes decoded: W2 (WSPR), W15 (WSPR-15), F2, F5, F15,
                     F30 (FST4W-120 to -1800), or all; default W2,F2,F5 (the
                     15 and 30 minute modes asked for), but on 2200 and 630
                     W2,F2,F5,F15,F30. A band's own after a space or ';',
                     "W2,F2,F5 2200:F15,F30 630:all": a band named takes its
                     own, the list without a band every other (2200 and 630
                     too: their own default stands only without one); 80eu
                     and 60eu take 80's and 60's unless named. Each band
                     keeps only the band the decoders read (1500 Hz +- 375
                     above the dial), its longest mode's period: all modes,
                     about 11 MB a band
  --wspr-depth D     wsprd's and jt9's depth: fast, normal or deep (default):
                     wsprd -qB, -C 500 -o 4, -C 500 -o 4 -d
  --wspr-noise-cal DB
                     each WSPR band's noise is measured every 2 minutes (RMS
                     over the quiet seconds before and after the
                     transmissions, and FFT over the quietest three tenths
                     of the period's bins), as a density, dBFS/Hz: at the
                     receiver's input where it says its level (UberSDR,
                     ka9q; an HPSDR radio's attenuator taken out), else of
                     its IQ. DB, measured for your receiver, is added to make
                     it dBm/Hz: one for every band, or a band's own as
                     --wspr-modes gives them, "-130 20:-128.5"
  --wspr-threads N   WSPR decoders run at once (1-64; default half the
                     cores, at least 2, at most 4); a band and mode one at a
                     time
  --fst4w-threads N  FST4W decoders run at once, a pool apart from WSPR's
                     (1-64; default half the cores, at least 2, at most 4);
                     a band and mode one at a time, FST4W-1800 one at a
                     time (about 0.5 GB built in, 1.1 GB with jt9), a band's
                     FST4W modes one at a time built in
  --wsprd PATH       WSPR by a wsprd program, each period written as a WAV
                     file for it (/usr/bin/wsprd; on Windows
                     C:\WSJT\wsjtx\bin\wsprd.exe, where WSJT-X installs it),
                     not the built-in wsprd (the default: the same decodes,
                     in memory, no program or files)
  --fst4w-jt9        FST4W by the jt9 program (--jt9), each period written as
                     a WAV file for it, not the built-in FST4W decoder (the
                     default: jt9's decodes, in memory, no program or files;
                     a band's FST4W modes share one hash table, so a call
                     heard in one resolves its hashed messages in all)
  --fst4w-spread S   the built-in FST4W decoder's spread (the signal's
                     width, w50): fast (default: within 0.0001 Hz of jt9's,
                     several times cheaper), exact (jt9's to the bit) or off
                     (none measured)
  --wsprd-args ARGS  wsprd's flags in place of --wspr-depth's, built in or
                     not, "-C 500 -o 3 -d" (see wsprd's own usage); not -a,
                     -c, -0 or a file, nor -f or -m (each band's dial and
                     mode's)
  --wsprnet          upload WSPR and FST4W spots to wsprnet.org in MEPT
                     uploads (one a cycle, one spot a call a band, our
                     own call and calls cty.dat does not know left out), as
                     --wsprnet-call at the station's
                     locator; spots wait in /dev/shm (on Windows the
                     temporary directory) until wsprnet says it took them.
                     The WSPRnet tab also shows wspr.live's ranking of
                     every reporter (yesterday, the last 24 hours, today),
                     fetched from db1.wspr.live a minute after start and hourly
  --wsprnet-call CALL
                     the call uploaded as to wsprnet (default --call)
  --wsprnet-server URL
                     where uploads go (default http://wsprnet.org/meptspots.php)
  --jt9 PATH         the jt9 program FT8, FT4, FT2 and FST4W are decoded by
                     with --ft8-jt9, --ft4-jt9, --ft2-jt9, --fst4w-jt9
                     (default /usr/bin/jt9; on Windows
                     C:\WSJT\wsjtx\bin\jt9.exe)
  --no-preroll       a new track reads from when it was found, as before:
                     by default it reads the start of the mark that found it
                     too, which a caller's first element otherwise is lost to
                     (EZ2FOS for IZ2FOS)
  --static-filter MODE  what static crashes (lightning far off, lifting the
                     whole band for a few ms, several times a second) may do:
                     full (default): no track starts, and none is kept
                     running, on a signal over the threshold only because a
                     crash lifted the band; starts: none starts so, but
                     running tracks are kept by them; off: tracked as any
                     signal. The web page shows how often they come
  --cty FILE         cty.dat (default: live, the one fetched from AD1C's
                     country files at start and weekly, else the one found
                     beside the program, else the one built in)
  --scp FILE         MASTER.SCP (default: live, the one fetched from Super
                     Check Partial at start and daily, else the one found
                     beside the program, else the one built in)
  --bcn FILE         RBN's bcn.csv, the beacons /B calls are known by (default:
                     live, the latest fetched, else the one found beside the
                     program, else the one built in); a file given is used
                     always and never fetched over
  --patt3ch FILE     with --rbn, RBN's patt3ch.lst, the call shapes it takes
                     (default: as bcn.csv's); a file given is used always and
                     never fetched over
                     A FILE given to --cty, --scp, --calls, --bcn, --patt3ch,
                     --rtty-contests or --bad-calls is yours: used always, never fetched
                     over (fetching on or off), checked line by line before
                     the start (one that does not read stops it, saying
                     which line), and read again within seconds of changing
                     on disk (a change that does not read is not loaded: the
                     copy in use is kept, and the web page says why). One
                     uploaded on the web page's Resources tab (an admin's)
                     is used the same way where none is named
  --no-fetch         live, do not fetch cty.dat, MASTER.SCP,
                     cluster-cw-calls.txt, bcn.csv or patt3ch.lst (nor the
                     RBN reporter); use the ones beside the program, else the
                     ones built in (the latest there were at the build), never
                     a copy fetched by a run before
  --version          print the version and exit
  --config FILE      take every setting from FILE, a JSON config file
                     (config-file.md beside the README); with no other option. With no
                     arguments at all, the default file:
                     $XDG_CONFIG_HOME or ~/.config (Windows: %APPDATA%)
                     /ubersdr-skimmer/config.json; with none there, only the
                     web page, on 9101, saying how to give a source
  --write-config [FILE] [--all] [--force] OPTIONS
                     check OPTIONS as a run would and write them as a config
                     file (default the default file), then exit: --all every
                     key (null where not given), --force over a file that is
                     there
  --clear-cache      first empty ~/.cache/ubersdr-skimmer (the fetched lists
                     and FFTW wisdom; the RBN fingerprint is kept), so all
                     is fetched and learned afresh

output:
  --name NAME        the operator, as the telnet sign-on and RBN show it
                     (default: the receiver's callsign)
  --qth TEXT         the location (default: the receiver's)
  --locator GRID     6-character locator (default: the receiver's)
  --rbn              report spots to the Reverse Beacon Network, as RBN
                     Aggregator v6.7 does (see docs/rbn-protocol); live only
  --rbn-dry-run      sign on to RBN and judge spots, but upload none
  --rbn-call CALL    the call RBN knows this skimmer by, its spots as
                     CALL-# (default --call)
  --rbn-modes LIST   with --rbn, the modes whose spots go to RBN, of cw, rtty,
                     psk31, psk63, psk125, ft8 and ft4 (default all of them):
                     rtty,ft8 sends no others, cw CW's alone. They are
                     skimmed and spotted elsewhere all the same (telnet, PSK
                     Reporter, the web page); RTTY not sent, no RTTY skimmer
                     signs on to RBN
  --no-patt3ch       with --rbn, also send calls that fit no shape in RBN's
                     patt3ch.lst (with QRZ lookups, a call QRZ knows is sent
                     regardless)
  --rbn-watch        watch this skimmer's accuracy on RBN, live: RBN's CW
                     feed (telnet.reversebeacon.net:7000, logged in as the
                     RBN call) read for every skimmer's spots, and each of
                     ours whose call was busted (heard by few skimmers, a
                     spelling away from a call many heard there and then,
                     as RBN's bust lists count them) shown on the web
                     page's RBN Watch tab, with our bust rate over 15
                     minutes, an hour and 24 hours beside RBN's and each
                     skimmer software's (RBN's node list, fetched daily).
                     Kept over a restart. Live only; off by default
  --wsjtx PORT[:CAL] with --rbn, also spot FT8/FT4 CQs from WSJT-X on this UDP
                     port (calibration factor CAL, default 1); repeatable
  --agg-telnet PORT  with --rbn, the reporter's local-user telnet port (as
                     Aggregator's 7550: the spots sent to RBN, sh/dx)
  --wsjtx-out HOST:PORT
                     send the FT8, FT4, FT2, WSPR and FST4W decodes on as
                     WSJT-X sends its own to its UDP server, for GridTracker,
                     JTAlert and the like (WSJT-X's port is 2237; a
                     multicast group too; IPv6 as [ADDRESS]:PORT):
                     Heartbeat, Status around each dial's decodes, Decode,
                     WSPRDecode. JTTY's, JS8's, CW's and RTTY's are not
                     sent: WSJT-X sends none. Off by default
  --wsjtx-out-id ID  the instance's Id there (default "UberSDR Skimmer")
  --wsjtx-out-ttl N  a multicast group's TTL (default 1, as WSJT-X)
  --pskreporter      report spots to PSK Reporter (pskreporter.info) as
                     UberSDR reports its CW Skimmer's: every spot but CW's and
                     RTTY's heard ones (a call read in another station's text
                     need not have been received), as its mode, at most once
                     a call and band in 2 minutes, in a packet every 18-38 s;
                     as --psk-call, at the station's locator. Off by default;
                     live only
  --psk-call CALL    the call reported as to PSK Reporter (default --call)
  --pskreporter-antenna TEXT
                     the antenna, as PSK Reporter shows it (default none)
  --pskreporter-server HOST:PORT
                     where the packets go (default report.pskreporter.info:4739;
                     port 14739 there analyses them instead, at
                     pskreporter.info/cgi-bin/psk-analysis.pl)
  --spot-stream URL  where the spot stream goes (default
                     https://cluster.ubersdr.org): every validated spot of
                     every mode, as soon as it is heard (CW, RTTY and JTTY
                     one at a time; FT, WSPR and JS8 a band's decode cycle at
                     a time), never held back as a repeat, and the station's
                     setup (software, radio, bands and modes, decoder
                     choices: nothing personal, no figures). Over UDP,
                     compressed and signed: when this skimmer first
                     registers, the server gives it a key and the UDP host
                     and port to send to, both kept in spot-stream.key
                     beside the config file (or spot-stream-<call>.key, if
                     that one is another call's). A server away
                     is tried again, 2 s doubling to a minute, quietly. On by
                     default; live input only
  --no-spot-stream   send no spot stream
  --mqtt URL         publish to an MQTT broker (mqtt://HOST[:PORT], 1883 by
                     default; mqtts://HOST[:PORT] for TLS, 8883): every spot
                     of every mode on PREFIX/spots/MODE/BAND (as the web
                     page's /api/feed has it, with "spotted": whether it went
                     out or was held as a repeat), the skimmer's health
                     (/api/feed's) on PREFIX/health and, with --rbn-watch,
                     RBN Watch's live bust figures on PREFIX/rbn_watch, both
                     retained, every minute (health at once when its status
                     changes); PREFIX/status says online, or offline (the
                     connection's Last Will). A broker away is tried again,
                     2 s doubling to a minute, for as long as it takes. Needs
                     the web page (its figures). Off by default
  --mqtt-user USER   the broker's user name
  --mqtt-password PASS
                     and password
  --mqtt-topic PREFIX
                     the topics' prefix (default ubersdr-skimmer/CALL)
  --mqtt-ha [PREFIX] also Home Assistant MQTT discovery, under PREFIX (default
                     homeassistant): the status, RBN Watch's bust rates and
                     counts, spots a minute, spots sent to RBN, PSK Reporter
                     and the spot stream, receivers, CPU, memory
  --mqtt-insecure    take the broker's TLS certificate unchecked (one of its
                     own making)
  --mqtt-ubersdr [URL]
                     as an UberSDR addon, publish through the receiver's own
                     MQTT connection, by its addon ingest port (URL, default
                     port 6926 on --url's host; nothing to configure there):
                     the health and, with --rbn-watch, RBN Watch's live bust
                     figures, each minute, with their Home Assistant entities
                     when the receiver has discovery on. Never a spot: the
                     receiver publishes the skimmer's spots itself (from
                     /api/feed). Dormant while the receiver's MQTT is off.
                     Needs the web page. Off by default (on in Docker)
  --qrz-user USER --qrz-password PASS
                     look up each call spotted at QRZ.com (an XML Data
                     subscription): its position for the page's map, and
                     the grid square for PSK Reporter's spots. Off unless
                     both are given and the login at startup succeeds.
                     With --url the calls are asked of the UberSDR instead
                     (its /api/lookup, QRZ.com with the UberSDR's own login),
                     these needed only if it serves no lookups to this
                     skimmer: its lookup_services off, or this container
                     not in its lookup_services.trusted_containers
  --no-qrz           no lookups at all, not even the UberSDR's
  --qrz-validate     with QRZ lookups, spot only calls QRZ.com knows: a call
                     QRZ says it does not know is not spotted (asked again
                     after 24 h), and a spot waits up to 10 s for QRZ's
                     answer. Whenever QRZ cannot answer (down, an error, no
                     answer in time) the spot goes out as without it, and
                     the call is asked again at its next spot. Beacons are
                     not checked. Off by default
  --telnet PORT      DX-cluster telnet server (default 7300 when live, off for
                     --input); 0 turns it off. RTTY's spots on PORT+1, as
                     RTTY Skimmer Server; JTTY's on PORT+2; every mode's on
                     PORT+3, in RBN's own telnet lines (the mode after the
                     call; a digital spot at its dial, its grid where CW's
                     speed goes)
  --json             spots as JSON lines on stdout instead of cluster lines
  --web PORT         a web page on this port (default 9101 when live, off for
                     --input; 0 turns it off) for watching it work: spots and
                     why each was spotted, every band's spectrum and noise
                     floor, the decoder's tracks and the calls the spotter
                     is weighing, the RBN reporter, the reference files and
                     the log, live. Read-only and open to anyone who can
                     reach the port
  --web-root DIR     serve the page from DIR (a built web/dist) instead of
                     the copy built in
  --radio-password PW
                     a Radio tab (a WebSDR for one page at a time: an
                     --hpsdr radio's spare receiver; a 192 kHz channel of
                     its own on a --ka9q radiod, or session on the --url
                     receiver, made while a page has the tab open) tuned
                     only by a page that gives this; anyone may still watch
                     its spectrum. Before any --hpsdr or --ka9q, every
                     radio's (and the receiver's); after one, that radio's.
                     Default: anyone may tune it
  --no-radio         no Radio tab: before any --hpsdr or --ka9q, for none of
                     them (nor the receiver); after one, for that radio
  --admin-password-hash HASH
                     the web page's admin password, as --hash-password makes
                     it: with it, a run from a config file can be edited on
                     the Config tab, and any run restarted. No password, no
                     admin (the first-time setup sets one)
  --admin-allow LIST the addresses admin is allowed from, addresses and CIDR
                     ranges, IPv4 or IPv6: 192.168.1.0/24,10.8.0.5 (default:
                     any, with the password). Behind UberSDR's proxy, the
                     address it says (X-Real-IP)
  --hash-password    read a password from stdin, print its hash for
                     --admin-password-hash (admin.password_hash), and exit
  --tracks           print every station's decoded text as it changes,
                     instead of spots (with --json, as JSON)

decoder:
  --debounce D       dits a key change must last; the default (-1) follows
                     each signal's level
  --narrow HZ        width of the filter on each station's carrier that its
                     second reading hears (default 0: follows its speed)
  --single           read each station from the transform's bin alone, not
                     also through the narrow filter: half the CPU, fewer
                     weak stations
  --no-beam          settle each mark and gap as it ends, rather than weighing
                     them against the sender's own timing and the words
                     likely to be sent: a quarter less CPU, fewer stations
                     copied
  --calls FILE       calls heard on the air and how often, "CALL<tab>N" a
                     line, that the decoder expects beside those in
                     MASTER.SCP (default: live, the one fetched from
                     ubersdr.org at start and weekly, else
                     cluster-cw-calls.txt beside MASTER.SCP, else the one
                     built in)
  --rtty-contests FILE
                     what RTTY contest stations send, for spotting RTTY: the
                     words runners call CQ with (TEST, MKR, WPX...) and the
                     shapes of a report (599, 5NN), every contest's at once
                     (default: rtty-contests.txt beside cty.dat, else the one
                     built in; its comments say how to write one)
  --dc-guard         blank the window centre (only for hardware with a DC spike)
```
<!-- /options -->
