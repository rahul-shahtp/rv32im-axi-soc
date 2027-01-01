module axi_ram #(
    parameter AW = 16
)(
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

    localparam depth = (2 << (AW-2));
    reg [31:0] mem [0:depth-1];

    wire [AW-3:0] wr_idx  = wr_addr[AW-1:2];
    wire [AW-3:0] rd_idx  = rd_addr[AW-1:2];
    assign rd_data = mem[rd_idx];

    always @(posedge clk) begin
         if (wr_en) begin
            if (wr_strb[0])
                mem[wr_idx][7:0] <= wr_data[7:0];
            if (wr_strb[1])
                mem[wr_idx][15:8] <= wr_data[15:8];
            if (wr_strb[2])
                mem[wr_idx][23:16] <= wr_data[23:16];
            if (wr_strb[3])
                mem[wr_idx][31:24] <= wr_data[31:24];
        end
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
        .rd_data(rd_data)
    );

endmodule