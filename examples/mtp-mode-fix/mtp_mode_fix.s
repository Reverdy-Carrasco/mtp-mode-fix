/* mtp mode fix: a WAV copied to the unit over MTP arrives as it is.
 *
 * The OS receives a WAV piece by piece and reads each piece as it comes.
 *
 * 1. Where a frame stands across two pieces, its reader takes the bytes that are there, finds no whole frame in them and
 *    lets them go. All that follows is read a few bytes off: noise, or left for right. A plain header with 16 or 32 bits
 *    in stereo never cuts a frame; 24 bits always do, and so does a header that holds a title or a program's name.
 *    Place 0x8fcad55a: P5 the number of frames to read now, R0 the reader, CC which reader, P4 the file object. Here that
 *    number is held to the whole frames that have come. With none (a file cut short, at its end) it stays as it was.
 *
 * 2. The OS keeps the most it takes (six minutes on a track or a mixdown side) and drops the rest. When it drops, it moves
 *    the start of its buffer to the end, but not the count of bytes already used from that start. With such a count left
 *    over, the bytes still to use come out below zero, read as billions, and the loop that uses them up never ends.
 *    Place 0x8fcad7e8, the end of the way that drops: R0 the end of the buffer. The count is set back too.
 *
 * 3. The most frames a file may bring is one number for all of them, six minutes. A pack that has room for more on files of
 *    its own puts a function in the list mtp_mode_fix_most, which this pack offers by that name: four words, 0 where free,
 *        unsigned most(const void* file)      the most frames this file may bring, or 0: not a file of mine
 *    It is called in MTP while the file arrives, once a piece, with the firmware's file object. The first answer holds.
 *    Place 0x8fcad790: P4 the file object, R1 the number; R0, P0 and P1 are used behind it.
 *
 * 4. When MTP opens the OS ejects the tape, which stops it, but leaves the sound running: a held sequencer plays on, and so
 *    does the radio. Place 0x8c0c75f0, on the key thread, the call that starts MTP (R0 its argument), right behind the
 *    eject and on MTP's way only, not disk mode's. The sequencer of the instrument the unit is on, when it is on (0x8c0c1000), is
 *    switched off by the function the sequencer key calls (0x8c0c11b8; 0x08018d2c is the sequencers' controller). Its player's
 *    stop alone is not enough: ENDLESS in HOLD begins again at the next tick. HOLD stays as it was. The input, when it
 *    is on (0x8d504388: 2 is off) and the radio (0x11902e48: 2), is switched off by the input key's own function. */
.section .text
.align 2
.global mtp_mode_fix_drop
.type mtp_mode_fix_drop, STT_FUNC
mtp_mode_fix_drop:
    [P4 + 0x40] = R0;
    R1 = 0;
    [P4 + 0x48] = R1;
    SP += 0x20;
    (R7:4, P5:3) = [SP++];
    UNLINK;
    RTS;
.size mtp_mode_fix_drop, .-mtp_mode_fix_drop

.global mtp_mode_fix_whole
.type mtp_mode_fix_whole, STT_FUNC
mtp_mode_fix_whole:
    R2 = CC;
    R1 = [P5];
    [--SP] = R2;
    [--SP] = R0;
    [--SP] = R1;
    P1 = R0;
    R3 = W[P1 + 0x50] (Z);
    R2 = W[P1 + 0x52] (Z);
    R3 *= R2;
    R1 = R3 >> 3;
    R0 = 0;
    CC = R1 == 0;
    IF CC JUMP .Lcounted;
    R0 = [P4 + 0x40];
    R2 = [P4 + 0x3c];
    R0 = R0 - R2;
    R2 = [P4 + 0x48];
    R0 = R0 - R2;
    SP += -0xc;
    P2.H = 0x0402;
    P2.L = 0x058c;
    CALL (P2);
    SP += 0xc;
.Lcounted:
    R1 = [SP++];
    CC = R0 <= 0;
    IF CC JUMP .Las_it_was;
    CC = R0 < R1;
    IF CC R1 = R0;
.Las_it_was:
    R0 = [SP++];
    R3 = [SP++];
    R2 = R1 >>> 31;
    CC = R3;
    P2.H = 0x8fca;
    P2.L = 0xd568;
    IF !CC JUMP .Lother;
    P2.L = 0xd562;
.Lother:
    JUMP (P2);
.size mtp_mode_fix_whole, .-mtp_mode_fix_whole

.global mtp_mode_fix_limit
.type mtp_mode_fix_limit, STT_FUNC
mtp_mode_fix_limit:
    [--SP] = R0;
    [--SP] = P0;
    [--SP] = P1;
    [--SP] = (R7:7, P5:5);
    SP += -0xc;
    P5.H = mtp_mode_fix_most;
    P5.L = mtp_mode_fix_most;
    R7 = 4;
.Lnext:
    P1 = [P5++];
    CC = P1 == 0;
    IF CC JUMP .Lfree;
    R0 = P4;
    CALL (P1);
    CC = R0 == 0;
    IF !CC JUMP .Lanswered;
.Lfree:
    R7 += -1;
    CC = R7 == 0;
    IF !CC JUMP .Lnext;
    R0.H = 0x00f2;
    R0.L = 0x3fa0;
.Lanswered:
    R1 = R0;
    SP += 0xc;
    (R7:7, P5:5) = [SP++];
    P1 = [SP++];
    P0 = [SP++];
    R0 = [SP++];
    P2.H = 0x8fca;
    P2.L = 0xd798;
    JUMP (P2);
.size mtp_mode_fix_limit, .-mtp_mode_fix_limit

.global mtp_mode_fix_opens
.type mtp_mode_fix_opens, STT_FUNC
mtp_mode_fix_opens:
    [--SP] = RETS;
    [--SP] = R0;
    SP += -0xc;
    R0.H = 0x0801;
    R0.L = 0x8d2c;
    P1.H = 0x8c0c;
    P1.L = 0x1000;
    CALL (P1);
    CC = R0 == 0;
    IF CC JUMP .Lno_sequencer;
    R0.H = 0x0801;
    R0.L = 0x8d2c;
    R1 = 0;
    P1.H = 0x8c0c;
    P1.L = 0x11b8;
    CALL (P1);
.Lno_sequencer:
    P1.H = 0x1190;
    P1.L = 0x2e48;
    R0 = [P1];
    CC = R0 == 2;
    IF !CC JUMP .Lno_radio;
    P1.H = 0x8d50;
    P1.L = 0x4388;
    CALL (P1);
    CC = R0 == 2;
    IF CC JUMP .Lno_radio;
    P1.H = 0x8c0c;
    P1.L = 0xe99c;
    CALL (P1);
.Lno_radio:
    SP += 0xc;
    R0 = [SP++];
    RETS = [SP++];
    P1.H = 0x8fcb;
    P1.L = 0xbf88;
    JUMP (P1);
.size mtp_mode_fix_opens, .-mtp_mode_fix_opens

.section .bss
.align 4
.global mtp_mode_fix_most
.type mtp_mode_fix_most, STT_OBJECT
mtp_mode_fix_most:
    .space 16
.size mtp_mode_fix_most, .-mtp_mode_fix_most
