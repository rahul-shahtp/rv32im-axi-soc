module axi_uart #(
    parameter CLK_per_bit = 16
) (
    input          clk,
    input          rst,

    input   [31:0] awaddr,
    input          awvalid,
    output         awready,

    input   [31:0] wdata,
    input   [3:0]  wstrb,
    input          wvalid,
    output         wready,

    output  [1:0]  bresp,
    output         bvalid,
    input          bready,

    input   [31:0] araddr,
    input          arvalid,
    output         arready,

    output  [31:0] rdata,
    output  [1:0]  rresp,
    output         rvalid,
    input          rready,

    input         rx,
    output        tx,

    output       dbg_tx_valid,
    output [7:0] dbg_tx_byte
);

    wire        wr_en;
    wire [31:0] wr_addr;
    wire [31:0] wr_data;
    wire [3:0]  wr_strb;
    wire        rd_en;
    wire [31:0] rd_addr;
    wire [31:0] rd_data;

    reg [7:0]  tx_data_reg;
    reg [3:0]  tx_bit;
    reg [15:0] tx_cnt;
    reg        tx_busy_reg;
    reg        tx_out_reg;

    wire wr_txdata = wr_en && (wr_addr[7:0] == 8'h00);
    wire tx_start  = wr_txdata && wr_strb[0] && !tx_busy_reg;

    assign tx           = tx_out_reg;
    assign dbg_tx_valid = tx_start;
    assign dbg_tx_byte  = wr_data[7:0];

    always @(posedge clk) begin
        if(rst) begin
            tx_data_reg <= 8'h00;
            tx_bit      <= 4'h0;
            tx_cnt      <= 16'h0;
            tx_busy_reg <= 1'b0;
            tx_out_reg  <= 1'b1;
        end else begin
            if(!tx_busy_reg) begin
                tx_out_reg      <= 1'b1;
                if(tx_start) begin
                    tx_busy_reg <= 1'b1;
                    tx_data_reg <= wr_data[7:0];
                    tx_bit      <= 4'h0;
                    tx_cnt      <= 16'h0;
                    tx_out_reg  <= 1'b0;
                end
            end else begin
                if(tx_cnt == CLK_per_bit - 1) begin
                    tx_cnt <= 16'h0;
                    if(tx_bit == 4'h9) begin
                        tx_busy_reg <= 1'b0;
                        tx_out_reg  <= 1'b1;
                    end else begin
                        tx_bit      <= tx_bit + 1;
                        if (tx_bit == 4'h8) begin
                            tx_out_reg <= 1'b1;
                        end else begin
                            tx_out_reg <= tx_data_reg[tx_bit[2:0]];
                        end
                    end
                end else begin
                    tx_cnt <= tx_cnt + 16'h1;
                end
            end
        end
    end

    localparam [1:0] RX_IDLE  = 2'd0;
    localparam [1:0] RX_START = 2'd1;
    localparam [1:0] RX_DATA  = 2'd2;
    localparam [1:0] RX_STOP  = 2'd3;

    localparam RX_FIFO_AW    = 4;
    localparam RX_FIFO_DEPTH = (1 << RX_FIFO_AW);

    reg [1:0]  rx_state;
    reg [15:0] rx_cnt;
    reg [2:0]  rx_bit;
    reg [7:0]  rx_shift;

    reg [7:0]  rx_fifo [0:RX_FIFO_DEPTH-1];
    reg [RX_FIFO_AW-1:0] rx_wr_ptr;
    reg [RX_FIFO_AW-1:0] rx_rd_ptr;
    reg [RX_FIFO_AW:0]   rx_count;

    wire rx_empty   = (rx_count == 0);
    wire rx_full    = (rx_count == RX_FIFO_DEPTH);
    wire rx_pop     = rd_en && (rd_addr[7:0] == 8'h04) && !rx_empty;
    wire rx_push    = (rx_state == RX_STOP) && (rx_cnt == 0);
    wire rx_do_push = rx_push && (!rx_full || rx_pop);

    always @(posedge clk) begin
        if (rst) begin
            rx_state <= RX_IDLE;
            rx_cnt   <= 16'd0;
            rx_bit   <= 3'd0;
            rx_shift <= 8'h00;
        end else begin
            case (rx_state)
                RX_IDLE: begin
                    if (!rx) begin
                        rx_cnt   <= CLK_per_bit / 2;
                        rx_state <= RX_START;
                    end
                end
                RX_START: begin
                    if (rx_cnt == 0) begin
                        rx_cnt      <= CLK_per_bit - 1;
                        rx_bit      <= 3'd0;
                        rx_state    <= RX_DATA;
                    end else rx_cnt <= rx_cnt - 1;
                end
                RX_DATA: begin
                    if (rx_cnt == 0) begin
                        rx_shift[rx_bit] <= rx;
                        rx_cnt           <= CLK_per_bit - 1;
                        if (rx_bit == 3'd7) 
                        rx_state <= RX_STOP;
                        else                
                        rx_bit   <= rx_bit + 3'd1;
                    end else rx_cnt <= rx_cnt - 1;
                end
                RX_STOP: begin
                    if (rx_cnt == 0) begin
                        rx_state   <= RX_IDLE;
                    end else rx_cnt <= rx_cnt - 1;
                end
            endcase
        end
    end

    always @(posedge clk) begin
        if (rst) begin
            rx_wr_ptr <= {RX_FIFO_AW{1'b0}};
            rx_rd_ptr <= {RX_FIFO_AW{1'b0}};
            rx_count  <= {(RX_FIFO_AW+1){1'b0}};
        end else begin
            case ({rx_do_push, rx_pop})
                2'b10: begin
                    rx_fifo[rx_wr_ptr] <= rx_shift;
                    rx_wr_ptr <= rx_wr_ptr + 1'b1;
                    rx_count  <= rx_count + 1'b1;
                end
                2'b01: begin
                    rx_rd_ptr <= rx_rd_ptr + 1'b1;
                    rx_count  <= rx_count - 1'b1;
                end
                2'b11: begin
                    rx_fifo[rx_wr_ptr] <= rx_shift;
                    rx_wr_ptr          <= rx_wr_ptr + 1'b1;
                    rx_rd_ptr          <= rx_rd_ptr + 1'b1;
                end
                default: ;
            endcase
        end
    end

    reg [31:0] rd_data_c;
    always @(*) begin
        case (rd_addr[7:0])
            8'h04:   rd_data_c = rx_empty ? 32'h0 : {24'h0, rx_fifo[rx_rd_ptr]};
            8'h08:   rd_data_c = {30'h0, !rx_empty, tx_busy_reg};
            default: rd_data_c = 32'h0;
        endcase
    end

    axi_lite_regif u_regif (
        .clk(clk),
        .rst(rst),
        .awaddr(awaddr),
        .awvalid(awvalid),
        .awready(awready),
        .wdata(wdata),
        .wstrb(wstrb),
        .wvalid(wvalid),
        .wready(wready),
        .bresp(bresp),
        .bvalid(bvalid),
        .bready(bready),
        .araddr(araddr),
        .arvalid(arvalid),
        .arready(arready),
        .rdata(rdata),
        .rresp(rresp),
        .rvalid(rvalid),
        .rready(rready),
        .wr_en(wr_en),
        .wr_addr(wr_addr),
        .wr_data(wr_data),
        .wr_strb(wr_strb),
        .rd_en(rd_en),
        .rd_addr(rd_addr),
        .rd_data(rd_data_c)
    );

endmodule