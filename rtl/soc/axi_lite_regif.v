module axi_lite_regif #(
    parameter [1:0] BRESP_VALID = 2'b00,
    parameter [1:0] RRESP_VALID = 2'b00
)(
    input          clk,
    input          rst,

    // AXI-Lite interface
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

    // Simple register interface
    output        wr_en,
    output [31:0] wr_addr,
    output [31:0] wr_data,
    output [3:0]  wr_strb,
    output        rd_en,
    output [31:0] rd_addr,
    input  [31:0] rd_data
);

    reg        aw_pend;
    reg        w_pend;
    reg [31:0] awaddr_reg;
    reg [31:0] wdata_reg;
    reg [3:0]  wstrb_reg;
    reg        bvalid_reg;
    reg        rvalid_reg;
    reg [31:0] rdata_reg;
    
    assign awready = !aw_pend && !bvalid_reg;
    assign wready  = !w_pend  && !bvalid_reg;

    wire did_aw   = awvalid && awready;
    wire did_w    = wvalid  && wready;
    wire have_aw  = aw_pend || did_aw;
    wire have_w   = w_pend  || did_w;
    wire do_write = have_aw && have_w && !bvalid_reg;
    wire did_ar   = arvalid && arready;

    assign wr_en   = do_write;
    assign wr_addr = aw_pend ? awaddr_reg : awaddr;
    assign wr_data = w_pend  ? wdata_reg  : wdata;
    assign wr_strb = w_pend  ? wstrb_reg  : wstrb;
    assign rd_en   = did_ar;
    assign rd_addr = araddr;

    assign arready = !rvalid_reg;
    assign bvalid  = bvalid_reg;
    assign bresp   = BRESP_VALID;
    assign rvalid  = rvalid_reg;
    assign rresp   = RRESP_VALID;
    assign rdata   = rdata_reg;


    always @(posedge clk) begin
        if (rst) begin
            aw_pend    <= 1'b0;
            w_pend     <= 1'b0;
            awaddr_reg <= 32'h0;
            wdata_reg  <= 32'h0;
            wstrb_reg  <= 4'h0;
            bvalid_reg <= 1'b0;
            rvalid_reg <= 1'b0;
            rdata_reg  <= 32'h0;
        end else begin
            if (did_aw) begin
                aw_pend    <= 1'b1;
                awaddr_reg <= awaddr;
            end

            if (did_w) begin
                w_pend     <= 1'b1;
                wdata_reg  <= wdata;
                wstrb_reg  <= wstrb;
            end 

            if (do_write) begin
                aw_pend    <= 1'b0;
                w_pend     <= 1'b0;
                bvalid_reg <= 1'b1;
            end else if (bready && bvalid) begin
                bvalid_reg <= 1'b0;
            end

            if (did_ar) begin
                rvalid_reg <= 1'b1;
                rdata_reg  <= rd_data;
            end else if (rready && rvalid) begin
                rvalid_reg <= 1'b0;
            end
        end
    end

endmodule 
