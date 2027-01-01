module axi_gpio (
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

    input  [31:0] gpio_in,
    output [31:0] gpio_out,
    output [31:0] gpio_dir
);

    wire [31:0] wr_en;
    wire [31:0] wr_addr;
    wire [31:0] wr_data;
    wire [3:0]  wr_strb;
    wire        rd_en;
    wire [31:0] rd_addr;
    wire [31:0] rd_data;

    reg [31:0] gpio_out_reg;
    reg [31:0] gpio_dir_reg;

    always @(posedge clk) begin
        if(rst) begin
            gpio_out_reg <= 32'h0;
            gpio_dir_reg <= 32'h0;
        end else if (wr_en) begin
            case (wr_addr[7:0])
                8'h00 : gpio_out_reg <= wr_data;
                8'h08 : gpio_dir_reg <= wr_data;
                default : ;
            endcase
        end
    end

    assign gpio_out = gpio_out_reg;
    assign gpio_dir = gpio_dir_reg;

    reg [31:0] rd_data_c;

    always @(*) begin
        case (rd_addr[7:0])
            8'h00 : rd_data_c <= gpio_out_reg;
            8'h04 : rd_data_c <= gpio_in;
            8'h08 : rd_data_c <= gpio_dir_reg;
            default : rd_data_c <= 32'h0;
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