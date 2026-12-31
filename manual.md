# mtp mode fix

Makes WAV files copied over MTP arrive as they are, and stops the sequencer and the radio when MTP opens. Install it and forget it: there is nothing to set.

## What it fixes

- **Noise:** 24-bit WAVs, and some 32-bit ones, turned into noise.
- **Channels swapped:** some 16-bit stereo WAVs had left and right exchanged.
- **Blocked copy:** some 24-bit WAVs, and some longer than six minutes, blocked the unit.
- **Sequencer and radio:** they kept playing during MTP. They are now switched off when it opens; the OS already stopped the tape.

## Good to know

- After EJECT, press the sequencer key to switch the sequencer back on, and the input key for the radio.
- It works on tape tracks and mixdowns.
- Files copied before the pack was installed stay as they are. Copy them again.
- The OS keeps six minutes at most and drops the rest, unless another pack makes room for more.
- Keep the names the unit gives, such as `track_1.wav`. It refuses others.
