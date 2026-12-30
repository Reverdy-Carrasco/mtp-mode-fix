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
 *    Place 0x8fcad7e8, the end of the way that drops: R0 the end of the buffer. The count is set back too. */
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
