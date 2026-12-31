# mtp mode fix

An [open-field](https://github.com/LaP0573/open-field) pack for the OP-1 Field (OS 1.7.3). It repairs WAV import over MTP: tracks and mixdowns copied from a computer arrive as they are, and no longer block the unit. It also stops the sequencer and the radio when MTP opens.

<img src="picture.png" alt="A sound file with a check mark" width="300">

It is the companion of [disk mode fix](https://github.com/Reverdy-Carrasco/disk-mode-fix), which repairs disk mode.

## What it fixes

Three problems of the original OS, seen in the emulator without any pack: damaged imports, blocked copies, and sound that goes on during MTP.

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

When MTP opens (`SHIFT` + `COM`, then `T4`), the OS stops the tape but lets the rest play on. The pack also switches off:

- the **sequencer**, even in HOLD. Press the sequencer key to switch it back on;
- the **radio**. Press the input key to switch it back on.

## Install

1. Copy [`out/mtp mode fix.pack`](out/mtp%20mode%20fix.pack) into `packs/`, in **MTP** mode.
2. Restart the unit.

There is nothing to set. If the unit does not start, hold `Help` at boot to disable all packs, then delete the file.

## Good to know

- Files copied before the pack was installed stay as they are. Copy them again.
- The OS keeps six minutes at most on a track or a mixdown side. The pack does not change that by itself, but another pack that has room for more can ask for it (see below).
- Keep the names the unit gives, such as `track_1.wav`. It refuses others.
- If a copy has already blocked the unit, unplug it and restart it.

## State

**Version 3, 31 December 2026.** Validated on one OP-1 Field with a Linux computer: a 24-bit stereo file that blocked the copy without the pack arrived and played correctly with version 1, and a long mixdown was copied out and back in with version 2. Version 3 works on it too.

The rest was tested in the [op1emu](https://github.com/atticusmas/op1emu) emulator, by comparing the sound with the original: every case above, very short files, extended headers, and 18 other packs installed.

Not tested: Windows and macOS, floating-point WAVs, and presets.

## How it works

The OS receives a WAV in pieces and reads each piece as it comes.

| Address | Role |
|---|---|
| `0x8fcad55a` | Reads whole samples only. The OS lost the bytes of a sample cut between two pieces, and read the rest out of step |
| `0x8fcad7e8` | Clears a counter when sound past the limit is dropped. Without it, the OS could loop forever |
| `0x8c0c75f0` | When MTP opens, right after the tape is ejected: switches off the sequencer and the radio with the OS's own functions |
| `0x8fcad790` | Asks the other packs how long this file may be. With no answer, six minutes |

## For pack authors

The OS has one length limit for every imported WAV. A pack that stores longer sound can raise it for its own files, without touching the same place. `mtp mode fix` offers a list of four words, `mtp_mode_fix_most`; put the address of a function in the first free one (0), once, from your frame function:

```cpp
extern "C" volatile unsigned mtp_mode_fix_most[4] OP1F_NAMED("mtp_mode_fix_most") __attribute__((weak));

// The most frames this file may bring, or 0 when the file is not yours.
static unsigned most(const unsigned* file);

if (&mtp_mode_fix_most[0] != 0)
    for (unsigned i = 0; i < 4; ++i)
        if (!mtp_mode_fix_most[i]) { mtp_mode_fix_most[i] = (unsigned)&most; break; }
```

`file` is the firmware's file object. The word at `+0x7c` is the track's number, negative when it is not a track; the word at `+0x5c` is the partition, 8 and 9 for mixdown sides A and B. The first answer that is not 0 is used. Only answer with a length you really have room for: the OS writes that much.

## Build

In an open-field checkout with the open-xy toolchain, copy `examples/mtp-mode-fix/` into its `examples/`, then:

```bash
python3 -I tools/table_build.py --profile examples/mtp-mode-fix/profile.json --all
python3 -I tools/pack_build.py build3 \
    --recipe examples/mtp-mode-fix/recipe.json \
    --profile examples/mtp-mode-fix/profile.json \
    --out "out/mtp mode fix.pack"
```

Built with open-field commit `16a1918` and open-xy commit `f10f6bd`.

No firmware binary is in this repository.

## License

MIT, see [LICENSE](LICENSE). By Reverdy-Carrasco, on top of [open-field](https://github.com/LaP0573/open-field).
