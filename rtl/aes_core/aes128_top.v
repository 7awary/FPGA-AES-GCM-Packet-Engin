module aes128_top (
    input  wire         clk,            // نبضة الساعة (100 MHz)
    input  wire         rst_n,          // إعادة الضبط (Active Low)

    // واجهة المفاتيح (مع الطالب 5)
    input  wire [127:0] key_in,
    input  wire         key_valid,
    output reg          key_ready,
    input  wire         key_clear,
    output reg          key_cleared,

    // واجهة البيانات الداخلة (مع الطالب 4)
    input  wire [127:0] data_in,
    input  wire         data_in_valid,
    output reg          data_in_ready,

    // واجهة البيانات المشفرة الخارجة (مع الطالب 4)
    output reg  [127:0] data_out,
    output reg          data_out_valid,
    input  wire         data_out_ready
);

    // حالات آلة التحكم (FSM)
    localparam IDLE    = 2'b00;
    localparam READY   = 2'b01;
    localparam ENCRYPT = 2'b10;
    localparam DONE    = 2'b11;

    reg  [1:0]   state;
    reg  [3:0]   round_cnt;       // عداد الجولات (1 إلى 10)
    reg  [127:0] base_key;        // حفظ المفتاح الأصلي لتشفير بلوكات متتالية
    reg  [127:0] round_key_reg;   // مفتاح الجولة الحالية
    reg  [127:0] block_state_reg; // حالة البلوك المشفر أثناء الجولات

    // أسلاك الربط مع الوحدات الفرعية
    wire [127:0] next_round_key;
    wire [127:0] next_block_state;
    wire         is_final_round = (round_cnt == 4'd10);

    // استدعاء وحدة توليد مفتاح الجولة القادمة
    aes_key_expand u_key_expand (
        .key_in  (round_key_reg),
        .round   (round_cnt),
        .key_out (next_round_key)
    );

    // استدعاء وحدة تنفيذ الجولة الواحدة
    aes_round u_aes_round (
        .state_in       (block_state_reg),
        .round_key      (next_round_key),
        .is_final_round (is_final_round),
        .state_out      (next_block_state)
    );

    always @(posedge clk) begin
        if (!rst_n || key_clear) begin
            state           <= IDLE;
            round_cnt       <= 4'd0;
            base_key        <= 128'd0;
            round_key_reg   <= 128'd0;
            block_state_reg <= 128'd0;
            key_ready       <= 1'b1;
            data_in_ready   <= 1'b0;
            data_out_valid  <= 1'b0;
            data_out        <= 128'd0;
            key_cleared     <= key_clear;
        end else begin
            key_cleared <= 1'b0;

            case (state)
                IDLE: begin
                    key_ready <= 1'b1;
                    if (key_valid && key_ready) begin
                        base_key      <= key_in;
                        key_ready     <= 1'b0;
                        data_in_ready <= 1'b1;
                        state         <= READY;
                    end
                end

                READY: begin
                    if (data_in_valid && data_in_ready) begin
                        data_in_ready   <= 1'b0;
                        // تنفيذ الجولة التمهيدية (Round 0) لحظة الاستلام
                        block_state_reg <= data_in ^ base_key;
                        round_key_reg   <= base_key;
                        round_cnt       <= 4'd1;
                        state           <= ENCRYPT;
                    end
                end

                ENCRYPT: begin
                    // تحديث حالة البلوك ومفتاح الجولة في كل نبضة ساعة
                    block_state_reg <= next_block_state;
                    round_key_reg   <= next_round_key;

                    if (round_cnt == 4'd10) begin
                        data_out       <= next_block_state;
                        data_out_valid <= 1'b1;
                        state          <= DONE;
                    end else begin
                        round_cnt <= round_cnt + 4'd1;
                    end
                end

                DONE: begin
                    if (data_out_valid && data_out_ready) begin
                        data_out_valid <= 1'b0;
                        data_in_ready  <= 1'b1; // جاهز لبلوك جديد بنفس المفتاح
                        state          <= READY;
                    end
                end
            endcase
        end
    end

endmodule
