module axi_default_slave(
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
    input          rready
);

    wire        wr_en;
    wire [31:0] wr_addr;
    wire [31:0] wr_data;
    wire [3:0]  wr_strb;
    wire        rd_en;
    wire [31:0] rd_addr;
    wire [31:0] rd_data;


    axi_lite_regif #(
        .BRESP_VALID(2'b11),
        .RRESP_VALID(2'b11)
    ) u_regif(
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
        .rd_data(32'h0)
    );

endmodule