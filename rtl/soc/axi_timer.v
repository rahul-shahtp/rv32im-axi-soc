module axi_timer (
    input         clk,
    input         rst,

    input  [31:0] awaddr,
    input         awvalid,
    output        awready,
    input  [31:0] wdata,
    input  [3:0]  wstrb,
    input         wvalid,
    output        wready,
    output [1:0]  bresp,
    output        bvalid,
    input         bready,
    input  [31:0] araddr,
    input         arvalid,
    output        arready,
    output [31:0] rdata,
    output [1:0]  rresp,
    output        rvalid,
    input         rready
);

    wire        wr_en;
    wire [31:0] wr_addr;
    wire [31:0] wr_data;
    wire [3:0]  wr_strb;
    wire        rd_en;
    wire [31:0] rd_addr;

    reg [31:0] count_reg;
    reg        enable_reg;
    reg [31:0] compare_reg;
    reg        match_reg;

    always @(posedge clk) begin
        if (rst) begin
            count_reg   <= 32'h0;
            enable_reg  <= 1'b0;
            compare_reg <= 32'h0;
            match_reg   <= 1'b0;
        end else begin
            if (enable_reg) begin
                count_reg <= count_reg + 32'd1;
                if (count_reg == compare_reg) match_reg <= 1'b1;
            end
            if (wr_en) begin
                case (wr_addr[7:0])
                    8'h00: begin
                        if (wr_strb[0]) count_reg[7:0]   <= wr_data[7:0];
                        if (wr_strb[1]) count_reg[15:8]  <= wr_data[15:8];
                        if (wr_strb[2]) count_reg[23:16] <= wr_data[23:16];
                        if (wr_strb[3]) count_reg[31:24] <= wr_data[31:24];
                    end
                    8'h04: if (wr_strb[0]) enable_reg <= wr_data[0];
                    8'h08: begin
                        if (wr_strb[0]) compare_reg[7:0]   <= wr_data[7:0];
                        if (wr_strb[1]) compare_reg[15:8]  <= wr_data[15:8];
                        if (wr_strb[2]) compare_reg[23:16] <= wr_data[23:16];
                        if (wr_strb[3]) compare_reg[31:24] <= wr_data[31:24];
                    end
                    8'h0C: if (wr_strb[0]) match_reg <= 1'b0;
                    default: ;
                endcase
            end
            if (rd_en && (rd_addr[7:0] == 8'h0C)) match_reg <= 1'b0;
        end
    end

    reg [31:0] rd_data_c;
    always @(*) begin
        case (rd_addr[7:0])
            8'h00:   rd_data_c = count_reg;
            8'h04:   rd_data_c = {31'h0, enable_reg};
            8'h08:   rd_data_c = compare_reg;
            8'h0C:   rd_data_c = {31'h0, match_reg};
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