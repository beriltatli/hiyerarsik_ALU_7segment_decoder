# Project 1 – Hierarchical Design: Digital Calculator (ALU + 7-Segment Decoder)

![Verilog](https://img.shields.io/badge/HDL-Verilog-blue) ![Simulator](https://img.shields.io/badge/simulated%20with-Icarus%20Verilog%2012-success) ![Course](https://img.shields.io/badge/course-EEM4005-orange) ![Style](https://img.shields.io/badge/design-hierarchical-8957e5) ![Tests](https://img.shields.io/badge/self--checking%20tests-2064%20passed-brightgreen) ![DigitalJS](https://img.shields.io/badge/demo-DigitalJS-informational)

A small **digital calculator** built hierarchically: a 4-bit ALU computes a result from `A`, `B` and an operation code, and a hexadecimal 7-segment decoder turns that result into display segments. A top module connects the two sub-modules by **named port instantiation** and an internal 4-bit bus.

![Block diagram](images/block_diagram.png)

## Table of contents
1. [Overview](#overview)
2. [Module hierarchy](#module-hierarchy)
3. [Port reference](#port-reference)
4. [Operations](#operations)
5. [Source files](#source-files)
6. [Verification](#verification)
7. [Results](#results)
8. [DigitalJS browser demo](#digitaljs-browser-demo)
9. [Running it yourself](#running-it-yourself)
10. [Repository layout](#repository-layout)

## Overview

| Block | Module | Style | Role |
|---|---|---|---|
| Arithmetic unit | `alu_4bit` (`u_alu`) | `always @(*)` + `case` | 8 operations on 4-bit `A`, `B` |
| Display driver | `seven_seg_decoder` (`u_dec`) | `always @(*)` + `case` | hex digit → segments a…g |
| Top level | `top_module` | structural | instantiates both, wires `alu_sonuc` between them |

The ALU result is **also** exported on `ALU_Out` (for LEDs) and the adder carry on `CarryOut`.

## Module hierarchy

```mermaid
flowchart TB
    T["top_module"] --> U1["u_alu : alu_4bit"]
    T --> U2["u_dec : seven_seg_decoder"]
    U1 -. "alu_sonuc[3:0]" .-> U2
```

```mermaid
flowchart LR
    A["A[3:0]"] --> ALU["u_alu"]
    B["B[3:0]"] --> ALU
    S["ALU_Sel[2:0]"] --> ALU
    ALU -- "alu_sonuc[3:0]" --> DEC["u_dec"]
    ALU --> CO["CarryOut"]
    ALU --> AO["ALU_Out[3:0]"]
    DEC --> SEG["seg_out[6:0]"]
```

## Port reference

**`top_module`**

| Port | Dir | Width | Description |
|---|---|:-:|---|
| `A` | in | 4 | operand A |
| `B` | in | 4 | operand B |
| `ALU_Sel` | in | 3 | operation code |
| `ALU_Out` | out | 4 | ALU result (to LEDs) |
| `CarryOut` | out | 1 | carry of the addition |
| `seg_out` | out | 7 | 7-segment drive, bit 0 = **a** … bit 6 = **g**, `1` = lit |

## Operations

| ALU_Sel | Operation | | ALU_Sel | Operation |
|:-:|---|---|:-:|---|
| `000` | A + B (with carry) | | `100` | A ^ B |
| `001` | A − B | | `101` | ~A |
| `010` | A & B | | `110` | A << 1 |
| `011` | A \| B | | `111` | A >> 1 |

## Source files

<details>
<summary><b>top_module.v</b> – hierarchy</summary>

```verilog
`timescale 1ns/1ps

// EEM4005 - Proje 1
// Hiyerarsik tasarim: ALU sonucu 7-segment gostergede gosterilir.
//
//   A[3:0] --+
//   B[3:0] --+--> [ alu_4bit ] --ALU_Out[3:0]--> [ seven_seg_decoder ] --> seg_out[6:0]
//   ALU_Sel -+              \--> CarryOut

module top_module (
    input  [3:0] A,
    input  [3:0] B,
    input  [2:0] ALU_Sel,
    output [3:0] ALU_Out,    // ALU sonucu (LED'ler icin)
    output       CarryOut,   // Elde biti
    output [6:0] seg_out     // 7-segment (seg_out[0]=a ... seg_out[6]=g)
);

    // ALU ile decoder arasindaki ic baglanti
    wire [3:0] alu_sonuc;

    alu_4bit u_alu (
        .A        (A),
        .B        (B),
        .ALU_Sel  (ALU_Sel),
        .ALU_Out  (alu_sonuc),
        .CarryOut (CarryOut)
    );

    seven_seg_decoder u_dec (
        .hex_in  (alu_sonuc),
        .seg_out (seg_out)
    );

    assign ALU_Out = alu_sonuc;

endmodule
```
</details>

<details>
<summary><b>alu.v</b> – <code>alu_4bit</code></summary>

```verilog
`timescale 1ns/1ps

// EEM4005 - Proje 1 (ALU modulu, Odev 4 tasarimi)
// 4 bitlik sentezlenebilir ALU - always @(*) ve case yapisi
//
// ALU_Sel  Islem
//  000     Toplama          A + B   (elde CarryOut'a)
//  001     Cikarma          A - B
//  010     AND              A & B
//  011     OR               A | B
//  100     XOR              A ^ B
//  101     NOT              ~A
//  110     Sola kaydirma    A << 1
//  111     Saga kaydirma    A >> 1

module alu_4bit (
    input      [3:0] A,
    input      [3:0] B,
    input      [2:0] ALU_Sel,
    output reg [3:0] ALU_Out,
    output reg       CarryOut
);

    always @(*) begin
        // Varsayilan degerler: tum kollarda atama yapilir, boylece latch olusmaz
        ALU_Out  = 4'b0000;
        CarryOut = 1'b0;

        case (ALU_Sel)
            3'b000:  {CarryOut, ALU_Out} = A + B;   // 5 bitlik sonuc: elde + 4 bit toplam
            3'b001:  ALU_Out = A - B;
            3'b010:  ALU_Out = A & B;
            3'b011:  ALU_Out = A | B;
            3'b100:  ALU_Out = A ^ B;
            3'b101:  ALU_Out = ~A;
            3'b110:  ALU_Out = A << 1;
            3'b111:  ALU_Out = A >> 1;
            default: begin
                ALU_Out  = 4'b0000;
                CarryOut = 1'b0;
            end
        endcase
    end

endmodule
```
</details>

<details>
<summary><b>decoder.v</b> – <code>seven_seg_decoder</code></summary>

```verilog
`timescale 1ns/1ps

// EEM4005 - Proje 1 (7-segment decoder modulu, Odev 3 tasarimi)
// 7-segment decoder - Davranissal (Behavioral) Modelleme
// seg_out[0]=a, [1]=b, [2]=c, [3]=d, [4]=e, [5]=f, [6]=g ; 1 = segment yanar

module seven_seg_decoder (
    input      [3:0] hex_in,
    output reg [6:0] seg_out
);

    always @(*) begin
        case (hex_in)
            //                   gfedcba
            4'h0:    seg_out = 7'b0111111;  // 0
            4'h1:    seg_out = 7'b0000110;  // 1
            4'h2:    seg_out = 7'b1011011;  // 2
            4'h3:    seg_out = 7'b1001111;  // 3
            4'h4:    seg_out = 7'b1100110;  // 4
            4'h5:    seg_out = 7'b1101101;  // 5
            4'h6:    seg_out = 7'b1111101;  // 6
            4'h7:    seg_out = 7'b0000111;  // 7
            4'h8:    seg_out = 7'b1111111;  // 8
            4'h9:    seg_out = 7'b1101111;  // 9
            4'hA:    seg_out = 7'b1110111;  // A
            4'hB:    seg_out = 7'b1111100;  // b
            4'hC:    seg_out = 7'b0111001;  // C
            4'hD:    seg_out = 7'b1011110;  // d
            4'hE:    seg_out = 7'b1111001;  // E
            4'hF:    seg_out = 7'b1110001;  // F
            default: seg_out = 7'b0000000;  // beklenmedik giris: hepsi sonuk
        endcase
    end

endmodule
```
</details>

<details>
<summary><b>testbench.v</b></summary>

```verilog
`timescale 1ns/1ps

module testbench;

    reg  [3:0] A, B;
    reg  [2:0] sel;
    wire [3:0] out;
    wire       cout;
    wire [6:0] seg;

    reg  [6:0] seg_tablo [0:15];
    reg  [4:0] beklenen;
    integer s, x, y;
    integer errors;
    integer t0;

    // Test edilecek en ust modul
    top_module uut (.A(A), .B(B), .ALU_Sel(sel), .ALU_Out(out), .CarryOut(cout), .seg_out(seg));

    // Bagimsiz referans: ALU sonucu ve elde
    function [4:0] alu_ref(input [2:0] s_, input [3:0] a_, input [3:0] b_);
        begin
            case (s_)
                3'd0: alu_ref = {1'b0, 4'd0} + a_ + b_;
                3'd1: alu_ref = {1'b0, a_ - b_};
                3'd2: alu_ref = {1'b0, a_ & b_};
                3'd3: alu_ref = {1'b0, a_ | b_};
                3'd4: alu_ref = {1'b0, a_ ^ b_};
                3'd5: alu_ref = {1'b0, ~a_};
                3'd6: alu_ref = {1'b0, a_ << 1};
                3'd7: alu_ref = {1'b0, a_ >> 1};
            endcase
        end
    endfunction

    // Girisi uygular; ALU cikisini, elde bitini ve 7-segment cikisini kontrol eder
    task apply(input [2:0] s_, input [3:0] a_, input [3:0] b_, input verbose);
        begin
            t0 = $time;
            sel = s_; A = a_; B = b_;
            #5;
            beklenen = alu_ref(s_, a_, b_);
            if ({cout, out} !== beklenen || seg !== seg_tablo[beklenen[3:0]]) begin
                errors = errors + 1;
                $display("HATA: Sel=%b A=%0d B=%0d Out=%0d Cout=%b seg=%b", s_, a_, b_, out, cout, seg);
            end
            if (verbose)
                $display("t=%0d ns | Sel=%b A=%2d B=%2d | Out=%h Cout=%b seg(gfedcba)=%b",
                         t0, s_, a_, b_, out, cout, seg);
            #5;
        end
    endtask

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, testbench);
        errors = 0;

        // Bagimsiz segment tablosu (gfedcba)
        seg_tablo[0]  = 7'b0111111; seg_tablo[1]  = 7'b0000110;
        seg_tablo[2]  = 7'b1011011; seg_tablo[3]  = 7'b1001111;
        seg_tablo[4]  = 7'b1100110; seg_tablo[5]  = 7'b1101101;
        seg_tablo[6]  = 7'b1111101; seg_tablo[7]  = 7'b0000111;
        seg_tablo[8]  = 7'b1111111; seg_tablo[9]  = 7'b1101111;
        seg_tablo[10] = 7'b1110111; seg_tablo[11] = 7'b1111100;
        seg_tablo[12] = 7'b0111001; seg_tablo[13] = 7'b1011110;
        seg_tablo[14] = 7'b1111001; seg_tablo[15] = 7'b1110001;

        // 1. asama: dalga formu icin 16 secili senaryo (0 - 160 ns), her islem en az bir kez
        apply(0, 3,  4,  1);
        apply(0, 9,  6,  1);
        apply(0, 15, 1,  1);
        apply(0, 15, 15, 1);
        apply(1, 9,  4,  1);
        apply(1, 3,  5,  1);
        apply(2, 12, 10, 1);
        apply(3, 12, 10, 1);
        apply(4, 12, 10, 1);
        apply(5, 5,  0,  1);
        apply(5, 4,  0,  1);
        apply(6, 6,  0,  1);
        apply(6, 9,  0,  1);
        apply(7, 11, 0,  1);
        apply(7, 1,  0,  1);
        apply(0, 7,  7,  1);

        // 2. asama: 8 islem x 16 x 16 tum kombinasyonlar (VCD kaydi kapali)
        $dumpoff;
        for (s = 0; s < 8; s = s + 1)
            for (x = 0; x < 16; x = x + 1)
                for (y = 0; y < 16; y = y + 1)
                    apply(s[2:0], x[3:0], y[3:0], 0);

        $display("--------------------------------------------------");
        $display("Toplam 2064 test uygulandi, hata sayisi = %0d", errors);
        if (errors == 0) $display("SONUC: BASARILI");
        else             $display("SONUC: BASARISIZ");
        $finish;
    end

endmodule
```
</details>

## Verification

The testbench is **self-checking**. For each stimulus it checks three things against independently computed references:

1. `ALU_Out` equals the expected ALU result,
2. `CarryOut` equals the expected carry (only the addition can set it),
3. `seg_out` equals the expected 7-segment pattern from a look-up table for the *expected* result – this proves that the two modules are connected correctly, not just that each works alone.

Stimulus: 16 directed corner cases + exhaustive 8 opcodes × 16 × 16 = 2048 vectors → **2064 checks**.

## Results

```text
Toplam 2064 test uygulandi, hata sayisi = 0
SONUC: BASARILI            (= "2064 tests applied, 0 errors – PASSED")
```

### What the display shows for `A = 9`, `B = 7`

| ALU_Sel | Op | ALU_Out | CarryOut | seg_out `gfedcba` | Display |
|:-:|:-:|:-:|:-:|:-:|:-:|
| `000` | ADD | `0000` (0) | 1 | `0111111` | **0** |
| `001` | SUB | `0010` (2) | 0 | `1011011` | **2** |
| `010` | AND | `0001` (1) | 0 | `0000110` | **1** |
| `011` | OR | `1111` (15) | 0 | `1110001` | **F** |
| `100` | XOR | `1110` (14) | 0 | `1111001` | **E** |
| `101` | NOT A | `0110` (6) | 0 | `1111101` | **6** |
| `110` | A<<1 | `0010` (2) | 0 | `1011011` | **2** |
| `111` | A>>1 | `0100` (4) | 0 | `1100110` | **4** |

![Display per operation](images/operations_display.png)

### Waveform (`A = 9`, `B = 7`, opcode stepping 0 → 7)

![Waveform](images/waveform.png)

### All sixteen display characters

Using `ALU_Sel = 000` with `A = 0` and `B = 0 … F` the ALU passes `B` through, so the display sweeps through every hexadecimal glyph:

![All digits](images/all_digits.png)

### Coverage of the exhaustive run

Every one of the 16 glyphs appears many times during the 2048-vector sweep:

![Coverage](images/coverage.png)

## DigitalJS browser demo

[DigitalJS](https://digitaljs.tilk.eu/) synthesises Verilog in the browser (Yosys) and animates the circuit. An 8-bit output called `display7` is drawn automatically as a real **7-segment display** (bit order `{dp, a, b, c, d, e, f, g}`), and each 1-bit input becomes a clickable button. `dj_buton.v` is a thin wrapper that adapts `top_module` to that convention:

```verilog
assign display7 = {1'b0, seg[0], seg[1], seg[2], seg[3], seg[4], seg[5], seg[6]};
```

To try it:

1. Open DigitalJS Online and create a new project.
2. Upload `dj_buton.v`, `top_module.v`, `alu.v` and `decoder.v`.
3. Set `dj_buton` as the top module and synthesise.
4. Click the buttons `a0…a3`, `b0…b3`, `s0…s2` and watch the display and `y0…y3` / `cout` change.

## Running it yourself

```bash
iverilog -g2012 -o sim top_module.v alu.v decoder.v testbench.v
vvp sim
```

(`dj_buton.v` is only needed for the DigitalJS demo.)

## Repository layout

```text
.
├── top_module.v    # top level: instantiates u_alu and u_dec
├── alu.v           # alu_4bit
├── decoder.v       # seven_seg_decoder
├── testbench.v     # self-checking testbench, 2064 checks
├── dj_buton.v      # wrapper for the DigitalJS button demo
├── images/         # block diagram, display renders, waveform, coverage
└── README.md
```

## Author

**Beril TATLI** – Student ID 240603062 – EEM4005 Verilog HDL course.
