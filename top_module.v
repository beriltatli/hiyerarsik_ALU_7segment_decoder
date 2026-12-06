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
