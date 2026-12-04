module aes_round (
    input  wire [127:0] state_in,
    input  wire [127:0] round_key,
    input  wire         is_final_round, // تكون 1 في الجولة رقم 10 فقط
    output wire [127:0] state_out
);

    wire [127:0] sub_bytes_out;
    wire [127:0] shift_rows_out;
    wire [127:0] mix_cols_out;

    // 1. SubBytes: استدعاء 16 S-Box بالتوازي
    genvar i;
    generate
        for (i = 0; i < 16; i = i + 1) begin : sbox_gen
            aes_sbox u_sbox (
                .in_byte  (state_in[127 - i*8 : 120 - i*8]),
                .out_byte (sub_bytes_out[127 - i*8 : 120 - i*8])
            );
        end
    endgenerate

    // تقسيم الناتج إلى 16 بايت (s0 إلى s15) لسهولة التوصيل
    wire [7:0] s [0:15];
    generate
        for (i = 0; i < 16; i = i + 1) begin : byte_split
            assign s[i] = sub_bytes_out[127 - i*8 : 120 - i*8];
        end
    endgenerate

    // 2. ShiftRows: إعادة ترتيب الأسلاك مباشرة (بدون بوابات منطقية)
    assign shift_rows_out = {
        s[0],  s[5],  s[10], s[15], // العمود 0
        s[4],  s[9],  s[14], s[3],  // العمود 1
        s[8],  s[13], s[2],  s[7],  // العمود 2
        s[12], s[1],  s[6],  s[11]  // العمود 3
    };

    // دالة الضرب في 2 داخل حقل غالوا GF(2^8) لعملية MixColumns
    function [7:0] xtime(input [7:0] b);
        xtime = {b[6:0], 1'b0} ^ (b[7] ? 8'h1b : 8'h00);
    endfunction

    // 3. MixColumns: خلط كل عمود (4 بايت) مع بعضه
    wire [7:0] m [0:15];
    generate
        for (i = 0; i < 4; i = i + 1) begin : mix_col_gen
            wire [7:0] c0 = shift_rows_out[127 - i*32 : 120 - i*32];
            wire [7:0] c1 = shift_rows_out[119 - i*32 : 112 - i*32];
            wire [7:0] c2 = shift_rows_out[111 - i*32 : 104 - i*32];
            wire [7:0] c3 = shift_rows_out[103 - i*32 : 96  - i*32];

            assign m[i*4 + 0] = xtime(c0) ^ (xtime(c1) ^ c1) ^ c2 ^ c3;
            assign m[i*4 + 1] = c0 ^ xtime(c1) ^ (xtime(c2) ^ c2) ^ c3;
            assign m[i*4 + 2] = c0 ^ c1 ^ xtime(c2) ^ (xtime(c3) ^ c3);
            assign m[i*4 + 3] = (xtime(c0) ^ c0) ^ c1 ^ c2 ^ xtime(c3);
        end
    endgenerate

    assign mix_cols_out = {
        m[0],  m[1],  m[2],  m[3],
        m[4],  m[5],  m[6],  m[7],
        m[8],  m[9],  m[10], m[11],
        m[12], m[13], m[14], m[15]
    };

    // 4. AddRoundKey: تخطي MixColumns في الجولة الأخيرة ثم XOR مع المفتاح
    wire [127:0] pre_key_data = is_final_round ? shift_rows_out : mix_cols_out;
    assign state_out = pre_key_data ^ round_key;

endmodule
