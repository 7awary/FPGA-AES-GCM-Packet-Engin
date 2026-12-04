`timescale 1ns / 1ps

module tb_aes128;

    reg          clk;
    reg          rst_n;
    reg  [127:0] key_in;
    reg          key_valid;
    wire         key_ready;
    reg          key_clear;
    wire         key_cleared;
    reg  [127:0] data_in;
    reg          data_in_valid;
    wire         data_in_ready;
    wire [127:0] data_out;
    wire         data_out_valid;
    reg          data_out_ready;

    aes128_top uut (
        .clk            (clk),
        .rst_n          (rst_n),
        .key_in         (key_in),
        .key_valid      (key_valid),
        .key_ready      (key_ready),
        .key_clear      (key_clear),
        .key_cleared    (key_cleared),
        .data_in        (data_in),
        .data_in_valid  (data_in_valid),
        .data_in_ready  (data_in_ready),
        .data_out       (data_out),
        .data_out_valid (data_out_valid),
        .data_out_ready (data_out_ready)
    );

    always #5 clk = ~clk;

    // النتيجة القياسية لاختبار NIST
    localparam [127:0] EXPECTED_1 = 128'h69c4e0d86a7b0430d8cdb78070b4c55a;
    // نتيجة تشفير بلوك ثانٍ (كل أصفار) بنفس المفتاح
    localparam [127:0] EXPECTED_2 = 128'hc6a13b37878f5b826f4f8162a1c8d879;

    initial begin
        clk            = 0;
        rst_n          = 0;
        key_in         = 128'd0;
        key_valid      = 0;
        key_clear      = 0;
        data_in        = 128'd0;
        data_in_valid  = 0;
        data_out_ready = 1;

        #20;
        rst_n = 1;
        #10;

        // --- الاختبار 1: تحميل المفتاح وتشفير البلوك الأول (NIST) ---
        wait(key_ready == 1'b1);
        @(posedge clk);
        key_in    <= 128'h000102030405060708090a0b0c0d0e0f;
        key_valid <= 1'b1;
        @(posedge clk);
        key_valid <= 1'b0;

        wait(data_in_ready == 1'b1);
        @(posedge clk);
        data_in       <= 128'h00112233445566778899aabbccddeeff;
        data_in_valid <= 1'b1;
        @(posedge clk);
        data_in_valid <= 1'b0;

        wait(data_out_valid == 1'b1);
        @(posedge clk);
        if (data_out == EXPECTED_1)
            $display("[PASS] Test 1 (NIST Vector): %h", data_out);
        else
            $display("[FAIL] Test 1: Expected %h, Got %h", EXPECTED_1, data_out);

        // --- الاختبار 2: تشفير بلوك ثانٍ متتالٍ بنفس المفتاح ---
        wait(data_in_ready == 1'b1);
        @(posedge clk);
        data_in       <= 128'h00000000000000000000000000000000;
        data_in_valid <= 1'b1;
        @(posedge clk);
        data_in_valid <= 1'b0;

        wait(data_out_valid == 1'b1);
        @(posedge clk);
        if (data_out == EXPECTED_2)
            $display("[PASS] Test 2 (Consecutive Block): %h", data_out);
        else
            $display("[FAIL] Test 2: Expected %h, Got %h", EXPECTED_2, data_out);

        // --- الاختبار 3: فحص مسح المفتاح الفوري (Zeroization) ---
        #20;
        @(posedge clk);
        key_clear <= 1'b1;
        @(posedge clk);
        key_clear <= 1'b0;
        @(posedge clk);
        if (key_cleared == 1'b1 && data_out == 128'd0)
            $display("[PASS] Test 3 (Key Zeroization Verified)");
        else
            $display("[FAIL] Test 3 (Key Clear Failed)");

        #30;
        $finish;
    end

endmodule
