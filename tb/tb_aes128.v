`timescale 1ns / 1ps

module tb_aes128;

    // إشارات الاختبار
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

    // استدعاء نواة التشفير (DUT - Design Under Test)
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

    // توليد نبضة ساعة 100 MHz (فترة 10ns)
    always #5 clk = ~clk;

    // النتيجة القياسية المتوقعة من NIST FIPS 197
    localparam [127:0] EXPECTED_CIPHER = 128'h69c4e0d86a7b0430d8cdb78070b4c55a;

    initial begin
        // 1. تهيئة الإشارات وعمل Reset
        clk            = 0;
        rst_n          = 0;
        key_in         = 128'd0;
        key_valid      = 0;
        key_clear      = 0;
        data_in        = 128'd0;
        data_in_valid  = 0;
        data_out_ready = 1; // المستقبل جاهز دائماً

        #20;
        rst_n = 1; // فك الـ Reset
        #10;

        // 2. إرسال المفتاح القياسي (محاكاة الطالب 5)
        wait(key_ready == 1'b1);
        @(posedge clk);
        key_in    <= 128'h000102030405060708090a0b0c0d0e0f;
        key_valid <= 1'b1;
        @(posedge clk);
        key_valid <= 1'b0;

        // 3. إرسال بلوك البيانات القياسي (محاكاة الطالب 4)
        wait(data_in_ready == 1'b1);
        @(posedge clk);
        data_in       <= 128'h00112233445566778899aabbccddeeff;
        data_in_valid <= 1'b1;
        @(posedge clk);
        data_in_valid <= 1'b0;

        // 4. انتظار انتهاء التشفير وفحص النتيجة
        wait(data_out_valid == 1'b1);
        @(posedge clk);

        $display("--------------------------------------------------");
        $display("Expected Ciphertext : %h", EXPECTED_CIPHER);
        $display("Actual Ciphertext   : %h", data_out);
        if (data_out == EXPECTED_CIPHER) begin
            $display("RESULT: [PASS] AES-128 Encryption Verified Successfully!");
        end else begin
            $display("RESULT: [FAIL] Mismatch detected!");
        end
        $display("--------------------------------------------------");

        // 5. اختبار مسح المفتاح (Key Zeroization)
        #20;
        @(posedge clk);
        key_clear <= 1'b1;
        @(posedge clk);
        key_clear <= 1'b0;

        #30;
        $finish;
    end

endmodule
