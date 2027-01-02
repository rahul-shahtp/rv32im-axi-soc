module core_bus_bridge (
    input clk,
    input rst,

    // core 
    input  [31:0]  if_addr,
    output [31:0]  if_instr,
    output         if_stall,

    input [31:0]  mem_addr,
    input [31:0]  mem_wdata,
    input [2:0]   mem_funct3,
    input         mem_read,
    input         mem_write,
    output [31:0] mem_rdata,
    output        mem_stall,

    input        core_hold,

    // axi-lite
    output [31:0] axi_awaddr,
    output        axi_awvalid,
    input         axi_awready,
    output [31:0] axi_wdata,
    output [3:0]  axi_wstrb,
    output        axi_wvalid,
    input         axi_wready,
    input  [1:0]  axi_bresp,
    input         axi_bvalid,
    output        axi_bready,
    output [31:0] axi_araddr,
    output        axi_arvalid,
    input         axi_arready,
    input  [31:0] axi_rdata,
    input  [1:0]  axi_rresp,
    input         axi_rvalid,
    output        axi_rready
);

    localparam [2:0] STATE_IDLE = 3'd0;
    localparam [2:0] STATE_AR   = 3'd1;
    localparam [2:0] STATE_R    = 3'd2;
    localparam [2:0] STATE_AW   = 3'd3;
    localparam [2:0] STATE_B    = 3'd4;

    reg [2:0]  state;
    reg [31:0] addr_reg;
    reg [31:0] wdata_reg;
    reg [3:0]  wstrb_reg;
    reg        req_data;
    reg        aw_done;
    reg        w_done;

    reg [2:0]  funct3_reg;
    reg [1:0]  addr_low_reg;
    
    reg [31:0] if_word_reg;
    reg [31:0] if_addr_reg;
    reg        if_valid_reg;

    wire if_hit = if_valid_reg && (if_addr == if_addr_reg);

    assign if_stall = !if_hit;
    assign if_instr = if_word_reg;

    reg    mem_done_reg;
    wire   mem_pending = mem_read || mem_write;
    wire   mem_req     = mem_pending && !mem_done_reg;

    assign mem_stall = mem_pending && !mem_done_reg;

    wire hold_off = core_hold || if_stall || mem_stall;

    reg [31:0] wdata_c;
    reg [3:0]  wstrb_c;

    always @(*) begin
        case (mem_funct3)
            3'b000: begin
                wdata_c = mem_wdata << (mem_addr[1:0]*8);
                wstrb_c = 4'b0001 << mem_addr[1:0];
            end
            3'b001: begin
                wdata_c = mem_addr[1] ? (mem_wdata << 16) : mem_wdata;
                wstrb_c = mem_addr[1] ? 4'b1100 : 4'b0011;
            end
            default: begin
                wdata_c = mem_wdata;
                wstrb_c = 4'b1111;
            end
        endcase
    end

    wire [31:0] rshift = m_rdata >> (addr_low_reg*8);
    wire [7:0]  rbyte  = rshift[7:0];
    wire [15:0] rhalf  = addr_low_reg[1] ? m_rdata[31:16] : m_rdata[15:0];

    reg [31:0] rdata_exit;

    always @(*) begin
        case (funct3_reg)
            3'b000: rdata_exit = {{24{rbyte[7]}}, rbyte};
            3'b001: rdata_exit = {{16{rhalf[15]}}, rhalf};
            3'b010: rdata_exit = {24'h0, rbyte};
            3'b011: rdata_exit = {16'h0, rhalf};
            default: rdata_exit = m_rdata;
        endcase
    end

    //axi outputs

    assign m_araddr  = addr_reg;
    assign m_arvalid = (state == S_AR);
    assign m_rready  = (state == S_R);

    assign m_awaddr  = addr_reg;
    assign m_awvalid = (state == S_AW) && !aw_done;
    assign m_wdata   = wdata_reg;
    assign m_wstrb   = wstrb_reg;
    assign m_wvalid  = (state == S_AW) && !w_done;
    assign m_bready  = (state == S_B);

     always @(posedge clk) begin
        if (rst) begin
            state        <= S_IDLE;
            addr_reg     <= 32'h0;
            wdata_reg    <= 32'h0;
            wstrb_reg    <= 4'h0;
            req_data     <= 1'b0;
            aw_done      <= 1'b0;
            w_done       <= 1'b0;
            funct3_reg   <= 3'b010;
            addr_low_reg <= 2'b00;
            if_word_reg  <= 32'h0;
            if_addr_reg  <= 32'h0;
            if_valid_reg <= 1'b0;
            mem_done_reg <= 1'b0;
            mem_rdata    <= 32'h0;
        end else begin
            if (!hold_eff) 
            mem_done_reg <= 1'b0;

            case (state)
                S_IDLE: begin
                    if (mem_req) begin
                        req_data     <= 1'b1;
                        funct3_reg   <= mem_funct3;
                        addr_low_reg <= mem_addr[1:0];
                        addr_reg     <= {mem_addr[31:2], 2'b00};
                        if (mem_read) begin
                            state <= S_AR;
                        end else begin
                            wdata_reg <= wdata_c;
                            wstrb_reg <= wstrb_c;
                            aw_done   <= 1'b0;
                            w_done    <= 1'b0;
                            state     <= S_AW;
                        end
                    end else if (!if_hit) begin
                        req_data  <= 1'b0;
                        addr_reg  <= {if_addr[31:2], 2'b00};
                        state     <= S_AR;
                    end
                end

                S_AR: begin
                    if (m_arready) state <= S_R;
                end

                S_R: begin
                    if (m_rvalid) begin
                        if (req_data) begin
                            mem_rdata    <= rdata_ext;
                            mem_done_reg <= 1'b1;
                        end else begin
                            if_word_reg  <= m_rdata;
                            if_addr_reg  <= addr_reg;
                            if_valid_reg <= 1'b1;
                        end
                        state <= S_IDLE;
                    end
                end

                S_AW: begin
                    if (m_awvalid && m_awready) aw_done <= 1'b1;
                    if (m_wvalid  && m_wready)  w_done  <= 1'b1;
                    if ((aw_done || (m_awvalid && m_awready)) &&
                        (w_done  || (m_wvalid  && m_wready)))
                        state <= S_B;
                end

                S_B: begin
                    if (m_bvalid) begin
                        mem_done_reg <= 1'b1;
                        state        <= S_IDLE;
                    end
                end

                default: state <= S_IDLE;
            endcase
        end
    end

endmodule
