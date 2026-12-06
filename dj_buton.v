// DigitalJS (web simulatoru) buton demosu: her giris biti ayri bir sanal buton,
// display7 cikisi DigitalJS'te gercek 7-segment display olarak cizilir.
// display7 = {dp, a, b, c, d, e, f, g}; top_module.v, alu.v ve decoder.v ile birlikte yuklenir.
module dj_buton (
    input a0, a1, a2, a3,
    input b0, b1, b2, b3,
    input s0, s1, s2,
    output y0, y1, y2, y3,
    output cout,
    output [7:0] display7
);
    wire [3:0] sonuc;
    wire [6:0] seg;
    top_module u_top (.A({a3,a2,a1,a0}), .B({b3,b2,b1,b0}), .ALU_Sel({s2,s1,s0}),
                      .ALU_Out(sonuc), .CarryOut(cout), .seg_out(seg));
    assign {y3,y2,y1,y0} = sonuc;
    assign display7 = {1'b0, seg[0], seg[1], seg[2], seg[3], seg[4], seg[5], seg[6]};
endmodule
