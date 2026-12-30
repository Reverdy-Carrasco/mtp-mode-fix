# mtp mode fix

An [open-field](https://github.com/LaP0573/open-field) pack for the OP-1 Field (OS 1.7.3). It repairs WAV import over MTP: tracks and mixdowns copied from a computer arrive as they are, and no longer block the unit.

<img src="picture.png" alt="A sound file with a check mark" width="300">

It is the companion of [disk mode fix](https://github.com/Reverdy-Carrasco/disk-mode-fix), which repairs disk mode.

## What it fixes

Two problems of the original OS, seen in the emulator without any pack:

| WAV copied to the unit | Without the pack | With the pack |
|---|---|---|
| 16-bit, plain | correct | correct |
| 16-bit stereo, with a title or a program's name before the sound | left and right channels swapped | correct |
| 24-bit | noise | correct |
| 24-bit, with information after the sound | the unit stops answering | correct |
| 32-bit stereo, plain | correct | correct |
| 32-bit, with a title or a program's name before the sound | noise | correct |
| Longer than six minutes | sometimes the unit stops answering | first six minutes kept (the OS's limit) |

Many audio programs write such information into their files.

## Install

1. Copy [`out/mtp mode fix.pack`](out/mtp%20mode%20fix.pack) into `packs/`, in **MTP** mode.
2. Restart the unit.

There is nothing to set. If the unit does not start, hold `Help` at boot to disable all packs, then delete the file.

## Good to know

- Files copied before the pack was installed stay as they are. Copy them again.
- The OS keeps six minutes at most on a track or a mixdown side. The pack does not change that.
- Keep the names the unit gives, such as `track_1.wav`. It refuses others.
- If a copy has already blocked the unit, unplug it and restart it.

## State

**Version 1, 30 December 2026.** Validated on one OP-1 Field with a Linux computer: a 24-bit stereo file that blocked the copy without the pack arrives and plays correctly with it.

The rest was tested in the [op1emu](https://github.com/atticusmas/op1emu) emulator, by comparing the sound with the original: every case above, very short files, extended headers, and 18 other packs installed.

Not tested: Windows and macOS, floating-point WAVs, and presets.

## How it works

The OS receives a WAV in pieces and reads each piece as it comes.

| Address | Role |
|---|---|
| `0x8fcad55a` | Reads whole samples only. The OS lost the bytes of a sample cut between two pieces, and read the rest out of step |
| `0x8fcad7e8` | Clears a counter when sound past the limit is dropped. Without it, the OS could loop forever |

## Build

In an open-field checkout with the open-xy toolchain, copy `examples/mtp-mode-fix/` into its `examples/`, then:

```bash
python3 -I tools/table_build.py --profile examples/mtp-mode-fix/profile.json --all
python3 -I tools/pack_build.py build3 \
    --recipe examples/mtp-mode-fix/recipe.json \
    --profile examples/mtp-mode-fix/profile.json \
    --out "out/mtp mode fix.pack"
```

Built with open-field commit `f30430a` and open-xy commit `f10f6bd`.

No firmware binary is in this repository.
