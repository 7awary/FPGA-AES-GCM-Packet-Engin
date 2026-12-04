module basys3_demo_top (
    input  wire       clk,    // ساعة البوردة 100MHz (Pin W5)
    input  wire       btnC,   // زر المنتصف للـ Reset (Pin U18)
    output reg  [1:0] led     // LED[0] للنجاح، LED[1] للفشل
);

    // مزامنة زر البوردة مع الساعة لمنع الاهتزاز الكهربائي (2-Stage Synchronizer)
    reg [1:0] rst_sync;
    always @(posedge clk) begin
        rst_sync <= {rst_sync[0], ~btnC};
    end
    wire rst_n = rst_sync[1];

    reg  [127:0] key_in;
    reg          key_valid;
    wire         key_ready;
    reg  [127:0] data_in;
    reg          data_in_valid;
    wire         data_in_ready;
    wire [127:0] data_out;
    wire         data_out_valid;

    // استدعاء نواتك الأساسية
    aes128_top u_aes (
        .clk            (clk),
        .rst_n          (rst_n),
        .key_in         (key_in),
        .key_valid      (key_valid),
        .key_ready      (key_ready),
        .key_clear      (1'b0),
        .key_cleared    (),
        .data_in        (data_in),
        .data_in_valid  (data_in_valid),
        .data_in_ready  (data_in_ready),
        .data_out       (data_out),
        .data_out_valid (data_out_valid),
        .data_out_ready (1'b1)
    );

    localparam [127:0] TEST_KEY  = 128'h000102030405060708090a0b0c0d0e0f;
    localparam [127:0] TEST_DATA = 128'h00112233445566778899aabbccddeeff;
    localparam [127:0] EXPECTED  = 128'h69c4e0d86a7b0430d8cdb78070b4c55a;

    reg [1:0] step;

    always @(posedge clk) begin
        if (!rst_n) begin
            step          <= 2'd0;
            key_valid     <= 1'b0;
            data_in_valid <= 1'b0;
            led           <= 2'b00;
        end else begin
            case (step)
                2'd0: begin // إرسال المفتاح
                    if (key_ready) begin
                        key_in    <= TEST_KEY;
                        key_valid <= 1'b1;
                        step      <= 2'd1;
                    end
                end
                2'd1: begin // إرسال البيانات
                    key_valid <= 1'b0;
                    if (data_in_ready) begin
                        data_in       <= TEST_DATA;
                        data_in_valid <= 1'b1;
                        step          <= 2'd2;
                    end
                end
                2'd2: begin // فحص النتيجة وإضاءة اللمبة
                    data_in_valid <= 1'b0;
                    if (data_out_valid) begin
                        if (data_out == EXPECTED)
                            led <= 2'b01; // نجاح (LED 0 يضيء)
                        else
                            led <= 2'b10; // خطأ (LED 1 يضيء)
                        step <= 2'd3;
                    end
                end
                2'd3: begin
                    // البقاء في هذه الحالة حتى يتم الضغط على زر Reset
                end
            endcase
        end
    end

endmodule
