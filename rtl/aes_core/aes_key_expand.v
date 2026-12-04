module aes_key_expand (
    input  wire [127:0] key_in,
    input  wire [3:0]   round,      // رقم الجولة من 1 إلى 10
    output wire [127:0] key_out
);

    wire [31:0] w0, w1, w2, w3;
    wire [31:0] w4, w5, w6, w7;
    wire [31:0] rot_w3, sub_w3;
    reg  [7:0]  rcon;

    // تقسيم المفتاح الحالي إلى 4 كلمات (Big-Endian)
    assign w0 = key_in[127:96];
    assign w1 = key_in[95:64];
    assign w2 = key_in[63:32];
    assign w3 = key_in[31:0];

    // تدوير البايتات لليسار بمقدار بايت واحد (RotWord)
    assign rot_w3 = {w3[23:0], w3[31:24]};

    // تمرير البايتات الأربعة على جدول S-Box (SubWord)
    aes_sbox sb0 (.in_byte(rot_w3[31:24]), .out_byte(sub_w3[31:24]));
    aes_sbox sb1 (.in_byte(rot_w3[23:16]), .out_byte(sub_w3[23:16]));
    aes_sbox sb2 (.in_byte(rot_w3[15:8]),  .out_byte(sub_w3[15:8]));
    aes_sbox sb3 (.in_byte(rot_w3[7:0]),   .out_byte(sub_w3[7:0]));

    // اختيار ثابت الجولة (Round Constant - Rcon)
    always @(*) begin
        case (round)
            4'd1:  rcon = 8'h01;
            4'd2:  rcon = 8'h02;
            4'd3:  rcon = 8'h04;
            4'd4:  rcon = 8'h08;
            4'd5:  rcon = 8'h10;
            4'd6:  rcon = 8'h20;
            4'd7:  rcon = 8'h40;
            4'd8:  rcon = 8'h80;
            4'd9:  rcon = 8'h1b;
            4'd10: rcon = 8'h36;
            default: rcon = 8'h00;
        endcase
    end

    // حساب كلمات المفتاح الجديد
    assign w4 = w0 ^ sub_w3 ^ {rcon, 24'h000000};
    assign w5 = w1 ^ w4;
    assign w6 = w2 ^ w5;
    assign w7 = w3 ^ w6;

    assign key_out = {w4, w5, w6, w7};

endmodule
