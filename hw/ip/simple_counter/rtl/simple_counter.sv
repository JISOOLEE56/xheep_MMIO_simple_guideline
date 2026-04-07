//register map
//0x00 : CTRL register(bit0 일 때 시작)
//0x04 : STATUS register(bit0 = done, bit1 = busy)
//0x08 : TARGET register(counter가 도달해야 하는 값)
//0x0C : VALUE register(counter의 현재 값, cpu가 읽어올 것)

module simple_counter #(
    parameter type reg_req_t = logic,
    parameter type reg_rsp_t = logic
) (
    input logic clk_i,
    input logic rst_ni,

    input  reg_req_t reg_req_i,
    output reg_rsp_t reg_rsp_o
);

  //--------------------------------
  // Register map
  //--------------------------------
  localparam logic [7:0] CTRL_ADDR = 8'h00;
  localparam logic [7:0] STATUS_ADDR = 8'h04;
  localparam logic [7:0] TARGET_ADDR = 8'h08;
  localparam logic [7:0] VALUE_ADDR = 8'h0C;

  //--------------------------------
  // Internal registers
  //--------------------------------
  logic [31:0] target_q;
  logic [31:0] counter_q;
  logic        busy_q;
  logic        done_q;

  //--------------------------------
  // Write pulse detection
  //--------------------------------
  logic        start_pulse;
  logic        target_we;

  assign start_pulse = reg_req_i.valid &&
                       reg_req_i.write &&
                       (reg_req_i.addr[7:0] == CTRL_ADDR) &&
                       reg_req_i.wdata[0];

  assign target_we = reg_req_i.valid && reg_req_i.write && (reg_req_i.addr[7:0] == TARGET_ADDR);

  //--------------------------------
  // Counter logic
  //--------------------------------
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      target_q  <= 32'd0;
      counter_q <= 32'd0;
      busy_q    <= 1'b0;
      done_q    <= 1'b0;
    end else begin
      // TARGET register write
      if (target_we) begin
        target_q <= reg_req_i.wdata;
      end

      // START pulse
      if (start_pulse) begin
        counter_q <= 32'd0;
        busy_q    <= 1'b1;
        done_q    <= 1'b0;
      end
      // Counting
      else
      if (busy_q) begin
        if (counter_q == target_q) begin
          busy_q <= 1'b0;
          done_q <= 1'b1;
        end else begin
          counter_q <= counter_q + 32'd1;
        end
      end
    end
  end

  //--------------------------------
  // Read response
  //--------------------------------
  always_comb begin
    reg_rsp_o.ready = 1'b1;
    reg_rsp_o.error = 1'b0;
    reg_rsp_o.rdata = 32'd0;

    if (reg_req_i.valid && !reg_req_i.write) begin
      case (reg_req_i.addr[7:0])
        CTRL_ADDR:   reg_rsp_o.rdata = 32'd0;
        STATUS_ADDR: reg_rsp_o.rdata = {30'd0, busy_q, done_q};
        TARGET_ADDR: reg_rsp_o.rdata = target_q;
        VALUE_ADDR:  reg_rsp_o.rdata = counter_q;
        default:     reg_rsp_o.rdata = 32'd0;
      endcase
    end
  end

endmodule
