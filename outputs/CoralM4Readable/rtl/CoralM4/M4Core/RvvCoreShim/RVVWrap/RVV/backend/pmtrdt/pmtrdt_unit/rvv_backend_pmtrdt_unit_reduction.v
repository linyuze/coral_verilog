// 原始实现  hdl/verilog/rvv/design/rvv_backend_pmtrdt_unit_reduction.sv
// 直接子实例  28 个，按下方实例名查找
// CoralNPU M4 | rvv_backend_pmtrdt_unit_reduction | SV → Verilog
module rvv_backend_pmtrdt_unit_reduction (
	clk_i,
	rst_n_i,
	rdt_uop_valid_i,
	rdt_uop_i,
	rdt_uop_ready_o,
	rdt_res_valid_o,
	rdt_res_o,
	rdt_res_ready_i,
	trap_flush_rvv_i
);
	reg _sv2v_0;
	input wire clk_i;  // 输入 时钟
	input wire rst_n_i;  // 输入 复位 n
	input rdt_uop_valid_i;  // 输入 rdt uop 有效
	input wire [542:0] rdt_uop_i;  // 输入 rdt uop
	output reg rdt_uop_ready_o;  // 输出 rdt uop 就绪
	output reg rdt_res_valid_o;  // 输出 rdt res 有效
	output reg [260:0] rdt_res_o;  // 输出 rdt res
	input rdt_res_ready_i;  // 输入 rdt res 就绪
	input trap_flush_rvv_i;  // 输入 陷阱 冲刷 rvv
	localparam ALU_WIDTH = 32;
	localparam ALU_BYTE = 4;
	localparam ALU_NUM_T0 = 2;
	localparam ALU_STAGE_NUM = 5'sd1;
	localparam VIOTA_STRIDE = 4;
	localparam M_SUM_NUM = 4;
	localparam ALU_NUM_T1 = 1;
	localparam ALU_NUM_T2 = 0;
	localparam ALU_NUM_T3 = 0;
	localparam ALU_NUM_T4 = 0;
	wire wsum;
	wire wsum_h;
	reg [127:0] widen_vs2;
	reg [31:0] widen_vs2_type;
	wire [50:0] alu_ctrl_t0;
	wire [50:0] alu_ctrl_t1;
	wire alu_t0_valid;
	wire alu_t1_valid;
	wire alu_t0_ready;
	wire alu_t1_ready;
	reg [63:0] src1_t0;
	reg [63:0] src2_t0;
	wire [63:0] dst_t0;
	wire [63:0] data_t1;
	wire [31:0] vs1_t0;
	wire [31:0] vs1_t1;
	wire [0:0] vm_state;
	reg [0:0] next_vm_state;
	reg state_en;
	reg vm_en;
	reg vm_last_opr;
	reg [7:0] vm_cnt;
	wire [7:0] vm_cnt_q;
	wire [16:0] vm_ctrl;
	wire [16:0] vm_ctrl_q;
	wire [127:0] vs2_m;
	wire [127:0] vs2_m_tail_tmp;
	wire [127:0] vs2_m_tail;
	wire [127:0] vs2_m_body;
	reg [127:0] vs2_m_d;
	wire [127:0] vs2_m_q;
	reg [127:0] vm_vs2;
	wire [15:0] vs2_m_t0;
	wire [15:0] vs2_m_t1;
	reg [27:0] vs2_m_sum_t0;
	wire [27:0] vs2_m_sum_t1;
	wire [50:0] alu_ctrl_t2;
	wire alu_t2_valid;
	wire alu_t2_ready;
	reg [31:0] src1_t1;
	reg [31:0] src2_t1;
	wire [31:0] dst_t1;
	wire [31:0] data_t2;
	wire [31:0] vs1_t2;
	wire [15:0] vs2_m_t2;
	reg [27:0] vs2_m_sum_t1_tmp;
	wire [27:0] vs2_m_sum_t2;
	wire [50:0] alu_ctrl_t3;
	wire alu_t3_valid;
	wire alu_t3_ready;
	reg [7:-8] src1_t2;
	reg [7:-8] src2_t2;
	wire [7:-8] dst_t2;
	wire [7:-8] data_t3;
	wire [31:0] vs1_t3;
	wire [15:0] vs2_m_t3;
	reg [27:0] vs2_m_sum_t2_tmp;
	wire [27:0] vs2_m_sum_t3;
	wire [50:0] alu_ctrl_t4;
	wire alu_t4_valid;
	wire alu_t4_ready;
	reg [7:-8] src1_t3;
	reg [7:-8] src2_t3;
	wire [7:-8] dst_t3;
	wire [7:-8] data_t4;
	wire [31:0] vs1_t4;
	wire [15:0] vs2_m_t4;
	reg [27:0] vs2_m_sum_t3_tmp;
	wire [27:0] vs2_m_sum_t4;
	wire [50:0] alu_ctrl_t5;
	wire alu_t5_valid;
	wire alu_t5_ready;
	reg [7:-8] src1_t4;
	reg [7:-8] src2_t4;
	wire [7:-8] dst_t4;
	wire [7:-8] data_t5;
	wire [31:0] vs1_t5;
	wire [15:0] vs2_m_t5;
	reg [27:0] vs2_m_sum_t4_tmp;
	wire [27:0] vs2_m_sum_t5;
	wire [127:0] viota_src2_t0;
	wire [127:0] viota_src2_t1;
	wire [31:0] vs1_rdt_vm_t0;
	wire [31:0] vs1_rdt_vm_t1;
	wire [127:0] viota_src2_t2;
	wire [31:0] vs1_rdt_vm_t2;
	wire [127:0] viota_src2_t3;
	wire [31:0] vs1_rdt_vm_t3;
	wire [127:0] viota_src2_t4;
	wire [31:0] vs1_rdt_vm_t4;
	wire [127:0] viota_src2_t5;
	wire [31:0] vs1_rdt_vm_t5;
	wire [50:0] alu_ctrl;
	wire alu_ctrl_valid;
	wire [31:0] rdt_vs2;
	wire [31:0] rdt_vs1;
	wire [7:0] rdt_src1_8b;
	wire [7:0] rdt_src2_8b;
	wire [7:0] rdt_vs1_8b;
	wire [7:0] rdt_vs2_8b;
	wire [7:0] dst_8b;
	wire [15:0] rdt_vs1_16b;
	wire [15:0] rdt_vs2_16b;
	wire [15:0] dst_16b;
	wire [31:0] rdt_vs1_32b;
	wire [31:0] rdt_vs2_32b;
	wire [31:0] dst_32b;
	reg [31:0] rdt_dst;
	reg [31:0] rdt_pre_dst;
	wire [31:0] viota_src1;
	wire [127:0] viota_src2;
	wire [15:0] viota_cin;
	wire [15:0] viota_cout;
	wire [127:0] viota_dst;
	genvar _gv_i_48;
	localparam VMUNARY0 = 6'b010100;
	localparam VWRXUNARY0 = 6'b010000;
	always @(*) begin
		if (_sv2v_0)
			;
		next_vm_state = 1'd0;
		state_en = 1'b0;
		vm_en = 1'b0;
		vm_last_opr = 1'b0;
		case (vm_state)
			1'd0:
				if (rdt_uop_valid_i & ((vm_ctrl[16-:6] == VWRXUNARY0) | (vm_ctrl[16-:6] == VMUNARY0))) begin
					if (vm_cnt < vm_ctrl[7-:8]) begin
						next_vm_state = 1'd1;
						state_en = 1'b1;
						vm_en = 1'b1;
					end
					else
						vm_last_opr = 1'b1;
				end
			default: begin
				if (vm_cnt >= vm_ctrl_q[7-:8]) begin
					next_vm_state = 1'd0;
					state_en = (vm_ctrl_q[16-:6] == VMUNARY0 ? rdt_uop_valid_i : 1'b1);
					vm_last_opr = 1'b1;
				end
				vm_en = 1'b1;
			end
		endcase
	end
	cdffr_658CF #(.INIT(1'd0)) vm_state_reg(
		.q_o(vm_state),
		.d_i(next_vm_state),
		.c_i(trap_flush_rvv_i),
		.e_i((state_en & alu_t0_valid) & alu_t0_ready),
		.clk_i(clk_i),
		.rst_n_i(rst_n_i)
	);
	always @(*) begin
		if (_sv2v_0)
			;
		case (vm_state)
			1'd0:
				case (vm_ctrl[16-:6])
					VMUNARY0:
						case (vm_ctrl[10-:3])
							3'd4: vm_cnt = 4;
							3'd3: vm_cnt = 8;
							default: vm_cnt = 16;
						endcase
					default: vm_cnt = 8;
				endcase
			default:
				case (vm_ctrl_q[16-:6])
					VMUNARY0:
						case (vm_ctrl_q[10-:3])
							3'd4: vm_cnt = vm_cnt_q + 4;
							3'd3: vm_cnt = vm_cnt_q + 8;
							default: vm_cnt = vm_cnt_q + 16;
						endcase
					default: vm_cnt = vm_cnt_q + 8;
				endcase
		endcase
	end
	cdffr_86348 vm_cnt_reg(
		.q_o(vm_cnt_q),
		.d_i(vm_cnt),
		.c_i(trap_flush_rvv_i),
		.e_i((vm_en & alu_t0_valid) & alu_t0_ready),
		.clk_i(clk_i),
		.rst_n_i(rst_n_i)
	);
	barrel_shifter #(.DATA_WIDTH(128)) u_tail(
		.din_i(128'b11111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111),
		.shift_amount_i(rdt_uop_i[491:485]),
		.shift_mode_i(2'b00),
		.dout_o(vs2_m_tail_tmp)
	);
	assign vs2_m_tail = (rdt_uop_i[492] ? 'b0 : vs2_m_tail_tmp);
	assign vs2_m_body = ~vs2_m_tail;
	assign vs2_m = (rdt_uop_i[212-:128] & (rdt_uop_i[475-:128] | {128 {rdt_uop_i[484]}})) & vs2_m_body;
	always @(*) begin
		if (_sv2v_0)
			;
		case (vm_state)
			1'd0:
				case (vm_ctrl[16-:6])
					VMUNARY0:
						case (vm_ctrl[10-:3])
							3'd4: vs2_m_d = vs2_m >> 4;
							3'd3: vs2_m_d = vs2_m >> 8;
							default: vs2_m_d = vs2_m >> 16;
						endcase
					default: vs2_m_d = vs2_m >> 8;
				endcase
			default:
				case (vm_ctrl_q[16-:6])
					VMUNARY0:
						case (vm_ctrl_q[10-:3])
							3'd4: vs2_m_d = vs2_m_q >> 4;
							3'd3: vs2_m_d = vs2_m_q >> 8;
							default: vs2_m_d = vs2_m_q >> 16;
						endcase
					default: vs2_m_d = vs2_m_q >> 8;
				endcase
		endcase
	end
	edff_0A9DE vs2_m_reg(
		.q_o(vs2_m_q),
		.d_i(vs2_m_d),
		.e_i((vm_en & alu_t0_valid) & alu_t0_ready),
		.clk_i(clk_i),
		.rst_n_i(rst_n_i)
	);
	assign vm_ctrl[16-:6] = rdt_uop_i[501-:6];
	assign vm_ctrl[7-:8] = rdt_uop_i[483-:8];
	assign vm_ctrl[10-:3] = rdt_uop_i[47-:3];
	cdffr_32FC7 vm_ctrl_reg(
		.q_o(vm_ctrl_q),
		.d_i(vm_ctrl),
		.c_i(trap_flush_rvv_i),
		.e_i(((vm_en & (vm_state == 1'd0)) & alu_t0_valid) & alu_t0_ready),
		.clk_i(clk_i),
		.rst_n_i(rst_n_i)
	);
	always @(*) begin
		if (_sv2v_0)
			;
		case (vm_state)
			1'd0:
				case (vm_ctrl[16-:6])
					VMUNARY0:
						case (vm_ctrl[10-:3])
							3'd4: begin : sv2v_autoblock_1
								reg signed [31:0] j;
								for (j = 0; j < 4; j = j + 1)
									vm_vs2[32 * j+:32] = {31'h00000000, vs2_m[j]};
							end
							3'd3: begin : sv2v_autoblock_2
								reg signed [31:0] j;
								for (j = 0; j < 8; j = j + 1)
									vm_vs2[16 * j+:16] = {15'h0000, vs2_m[j]};
							end
							default: begin : sv2v_autoblock_3
								reg signed [31:0] j;
								for (j = 0; j < 16; j = j + 1)
									vm_vs2[8 * j+:8] = {7'h00, vs2_m[j]};
							end
						endcase
					default: begin : sv2v_autoblock_4
						reg signed [31:0] j;
						for (j = 0; j < 8; j = j + 1)
							vm_vs2[16 * j+:16] = {15'h0000, vs2_m[j]};
					end
				endcase
			default:
				case (vm_ctrl_q[16-:6])
					VMUNARY0:
						case (vm_ctrl_q[10-:3])
							3'd4: begin : sv2v_autoblock_5
								reg signed [31:0] j;
								for (j = 0; j < 4; j = j + 1)
									vm_vs2[32 * j+:32] = {31'h00000000, vs2_m_q[j]};
							end
							3'd3: begin : sv2v_autoblock_6
								reg signed [31:0] j;
								for (j = 0; j < 8; j = j + 1)
									vm_vs2[16 * j+:16] = {15'h0000, vs2_m_q[j]};
							end
							default: begin : sv2v_autoblock_7
								reg signed [31:0] j;
								for (j = 0; j < 16; j = j + 1)
									vm_vs2[8 * j+:8] = {7'h00, vs2_m_q[j]};
							end
						endcase
					default: begin : sv2v_autoblock_8
						reg signed [31:0] j;
						for (j = 0; j < 8; j = j + 1)
							vm_vs2[16 * j+:16] = {15'h0000, vs2_m_q[j]};
					end
				endcase
		endcase
	end
	localparam VREDAND = 6'b000001;
	localparam VREDMAX = 6'b000111;
	localparam VREDMIN = 6'b000101;
	localparam VREDMINU = 6'b000100;
	localparam VWREDSUM = 6'b110001;
	localparam VWREDSUMU = 6'b110000;
	generate
		for (_gv_i_48 = 0; _gv_i_48 < ALU_NUM_T0; _gv_i_48 = _gv_i_48 + 1) begin : gen_src_t0
			localparam i = _gv_i_48;
			always @(*) begin
				if (_sv2v_0)
					;
				src2_t0[((i * 4) * 8) + 7-:8] = rdt_uop_i[85 + (8 * (8 * i))+:8];
				src2_t0[(((i * 4) + 1) * 8) + 7-:8] = rdt_uop_i[85 + (8 * ((8 * i) + 1))+:8];
				src2_t0[(((i * 4) + 2) * 8) + 7-:8] = rdt_uop_i[85 + (8 * ((8 * i) + 2))+:8];
				src2_t0[(((i * 4) + 3) * 8) + 7-:8] = rdt_uop_i[85 + (8 * ((8 * i) + 3))+:8];
				case (rdt_uop_i[501-:6])
					VMUNARY0, VWRXUNARY0: begin
						src2_t0[((i * 4) * 8) + 7-:8] = vm_vs2[8 * (8 * i)+:8];
						src2_t0[(((i * 4) + 1) * 8) + 7-:8] = vm_vs2[8 * ((8 * i) + 1)+:8];
						src2_t0[(((i * 4) + 2) * 8) + 7-:8] = vm_vs2[8 * ((8 * i) + 2)+:8];
						src2_t0[(((i * 4) + 3) * 8) + 7-:8] = vm_vs2[8 * ((8 * i) + 3)+:8];
					end
					VWREDSUMU, VWREDSUM: begin
						if (widen_vs2_type[(8 * i) * 2+:2] == 2'b11)
							src2_t0[((i * 4) * 8) + 7-:8] = widen_vs2[8 * (8 * i)+:8];
						else
							src2_t0[((i * 4) * 8) + 7-:8] = 8'h00;
						if (widen_vs2_type[((8 * i) + 1) * 2+:2] == 2'b11)
							src2_t0[(((i * 4) + 1) * 8) + 7-:8] = widen_vs2[8 * ((8 * i) + 1)+:8];
						else
							src2_t0[(((i * 4) + 1) * 8) + 7-:8] = 8'h00;
						if (widen_vs2_type[((8 * i) + 2) * 2+:2] == 2'b11)
							src2_t0[(((i * 4) + 2) * 8) + 7-:8] = widen_vs2[8 * ((8 * i) + 2)+:8];
						else
							src2_t0[(((i * 4) + 2) * 8) + 7-:8] = 8'h00;
						if (widen_vs2_type[((8 * i) + 3) * 2+:2] == 2'b11)
							src2_t0[(((i * 4) + 3) * 8) + 7-:8] = widen_vs2[8 * ((8 * i) + 3)+:8];
						else
							src2_t0[(((i * 4) + 3) * 8) + 7-:8] = 8'h00;
					end
					VREDMAX:
						case (rdt_uop_i[215-:3])
							3'd4: begin
								if (rdt_uop_i[53 + ((8 * i) * 2)+:2] != 2'b11)
									src2_t0[((i * 4) * 8) + 7-:8] = 8'h00;
								if (rdt_uop_i[53 + (((8 * i) + 1) * 2)+:2] != 2'b11)
									src2_t0[(((i * 4) + 1) * 8) + 7-:8] = 8'h00;
								if (rdt_uop_i[53 + (((8 * i) + 2) * 2)+:2] != 2'b11)
									src2_t0[(((i * 4) + 2) * 8) + 7-:8] = 8'h00;
								if (rdt_uop_i[53 + (((8 * i) + 3) * 2)+:2] != 2'b11)
									src2_t0[(((i * 4) + 3) * 8) + 7-:8] = 8'h80;
							end
							3'd3: begin
								if (rdt_uop_i[53 + ((8 * i) * 2)+:2] != 2'b11)
									src2_t0[((i * 4) * 8) + 7-:8] = 8'h00;
								if (rdt_uop_i[53 + (((8 * i) + 1) * 2)+:2] != 2'b11)
									src2_t0[(((i * 4) + 1) * 8) + 7-:8] = 8'h80;
								if (rdt_uop_i[53 + (((8 * i) + 2) * 2)+:2] != 2'b11)
									src2_t0[(((i * 4) + 2) * 8) + 7-:8] = 8'h00;
								if (rdt_uop_i[53 + (((8 * i) + 3) * 2)+:2] != 2'b11)
									src2_t0[(((i * 4) + 3) * 8) + 7-:8] = 8'h80;
							end
							default: begin
								if (rdt_uop_i[53 + ((8 * i) * 2)+:2] != 2'b11)
									src2_t0[((i * 4) * 8) + 7-:8] = 8'h80;
								if (rdt_uop_i[53 + (((8 * i) + 1) * 2)+:2] != 2'b11)
									src2_t0[(((i * 4) + 1) * 8) + 7-:8] = 8'h80;
								if (rdt_uop_i[53 + (((8 * i) + 2) * 2)+:2] != 2'b11)
									src2_t0[(((i * 4) + 2) * 8) + 7-:8] = 8'h80;
								if (rdt_uop_i[53 + (((8 * i) + 3) * 2)+:2] != 2'b11)
									src2_t0[(((i * 4) + 3) * 8) + 7-:8] = 8'h80;
							end
						endcase
					VREDMIN:
						case (rdt_uop_i[215-:3])
							3'd4: begin
								if (rdt_uop_i[53 + ((8 * i) * 2)+:2] != 2'b11)
									src2_t0[((i * 4) * 8) + 7-:8] = 8'hff;
								if (rdt_uop_i[53 + (((8 * i) + 1) * 2)+:2] != 2'b11)
									src2_t0[(((i * 4) + 1) * 8) + 7-:8] = 8'hff;
								if (rdt_uop_i[53 + (((8 * i) + 2) * 2)+:2] != 2'b11)
									src2_t0[(((i * 4) + 2) * 8) + 7-:8] = 8'hff;
								if (rdt_uop_i[53 + (((8 * i) + 3) * 2)+:2] != 2'b11)
									src2_t0[(((i * 4) + 3) * 8) + 7-:8] = 8'h7f;
							end
							3'd3: begin
								if (rdt_uop_i[53 + ((8 * i) * 2)+:2] != 2'b11)
									src2_t0[((i * 4) * 8) + 7-:8] = 8'hff;
								if (rdt_uop_i[53 + (((8 * i) + 1) * 2)+:2] != 2'b11)
									src2_t0[(((i * 4) + 1) * 8) + 7-:8] = 8'h7f;
								if (rdt_uop_i[53 + (((8 * i) + 2) * 2)+:2] != 2'b11)
									src2_t0[(((i * 4) + 2) * 8) + 7-:8] = 8'hff;
								if (rdt_uop_i[53 + (((8 * i) + 3) * 2)+:2] != 2'b11)
									src2_t0[(((i * 4) + 3) * 8) + 7-:8] = 8'h7f;
							end
							default: begin
								if (rdt_uop_i[53 + ((8 * i) * 2)+:2] != 2'b11)
									src2_t0[((i * 4) * 8) + 7-:8] = 8'h7f;
								if (rdt_uop_i[53 + (((8 * i) + 1) * 2)+:2] != 2'b11)
									src2_t0[(((i * 4) + 1) * 8) + 7-:8] = 8'h7f;
								if (rdt_uop_i[53 + (((8 * i) + 2) * 2)+:2] != 2'b11)
									src2_t0[(((i * 4) + 2) * 8) + 7-:8] = 8'h7f;
								if (rdt_uop_i[53 + (((8 * i) + 3) * 2)+:2] != 2'b11)
									src2_t0[(((i * 4) + 3) * 8) + 7-:8] = 8'h7f;
							end
						endcase
					VREDMINU, VREDAND: begin
						if (rdt_uop_i[53 + ((8 * i) * 2)+:2] != 2'b11)
							src2_t0[((i * 4) * 8) + 7-:8] = 8'hff;
						if (rdt_uop_i[53 + (((8 * i) + 1) * 2)+:2] != 2'b11)
							src2_t0[(((i * 4) + 1) * 8) + 7-:8] = 8'hff;
						if (rdt_uop_i[53 + (((8 * i) + 2) * 2)+:2] != 2'b11)
							src2_t0[(((i * 4) + 2) * 8) + 7-:8] = 8'hff;
						if (rdt_uop_i[53 + (((8 * i) + 3) * 2)+:2] != 2'b11)
							src2_t0[(((i * 4) + 3) * 8) + 7-:8] = 8'hff;
					end
					default: begin
						if (rdt_uop_i[53 + ((8 * i) * 2)+:2] != 2'b11)
							src2_t0[((i * 4) * 8) + 7-:8] = 8'h00;
						if (rdt_uop_i[53 + (((8 * i) + 1) * 2)+:2] != 2'b11)
							src2_t0[(((i * 4) + 1) * 8) + 7-:8] = 8'h00;
						if (rdt_uop_i[53 + (((8 * i) + 2) * 2)+:2] != 2'b11)
							src2_t0[(((i * 4) + 2) * 8) + 7-:8] = 8'h00;
						if (rdt_uop_i[53 + (((8 * i) + 3) * 2)+:2] != 2'b11)
							src2_t0[(((i * 4) + 3) * 8) + 7-:8] = 8'h00;
					end
				endcase
			end
			always @(*) begin
				if (_sv2v_0)
					;
				src1_t0[((i * 4) * 8) + 7-:8] = rdt_uop_i[85 + (8 * ((8 * i) + 4))+:8];
				src1_t0[(((i * 4) + 1) * 8) + 7-:8] = rdt_uop_i[85 + (8 * ((8 * i) + 5))+:8];
				src1_t0[(((i * 4) + 2) * 8) + 7-:8] = rdt_uop_i[85 + (8 * ((8 * i) + 6))+:8];
				src1_t0[(((i * 4) + 3) * 8) + 7-:8] = rdt_uop_i[85 + (8 * ((8 * i) + 7))+:8];
				case (rdt_uop_i[501-:6])
					VMUNARY0, VWRXUNARY0: begin
						src1_t0[((i * 4) * 8) + 7-:8] = vm_vs2[8 * ((8 * i) + 4)+:8];
						src1_t0[(((i * 4) + 1) * 8) + 7-:8] = vm_vs2[8 * ((8 * i) + 5)+:8];
						src1_t0[(((i * 4) + 2) * 8) + 7-:8] = vm_vs2[8 * ((8 * i) + 6)+:8];
						src1_t0[(((i * 4) + 3) * 8) + 7-:8] = vm_vs2[8 * ((8 * i) + 7)+:8];
					end
					VWREDSUMU, VWREDSUM: begin
						if (widen_vs2_type[((8 * i) + 4) * 2+:2] == 2'b11)
							src1_t0[((i * 4) * 8) + 7-:8] = widen_vs2[8 * ((8 * i) + 4)+:8];
						else
							src1_t0[((i * 4) * 8) + 7-:8] = 8'h00;
						if (widen_vs2_type[((8 * i) + 5) * 2+:2] == 2'b11)
							src1_t0[(((i * 4) + 1) * 8) + 7-:8] = widen_vs2[8 * ((8 * i) + 5)+:8];
						else
							src1_t0[(((i * 4) + 1) * 8) + 7-:8] = 8'h00;
						if (widen_vs2_type[((8 * i) + 6) * 2+:2] == 2'b11)
							src1_t0[(((i * 4) + 2) * 8) + 7-:8] = widen_vs2[8 * ((8 * i) + 6)+:8];
						else
							src1_t0[(((i * 4) + 2) * 8) + 7-:8] = 8'h00;
						if (widen_vs2_type[((8 * i) + 7) * 2+:2] == 2'b11)
							src1_t0[(((i * 4) + 3) * 8) + 7-:8] = widen_vs2[8 * ((8 * i) + 7)+:8];
						else
							src1_t0[(((i * 4) + 3) * 8) + 7-:8] = 8'h00;
					end
					VREDMAX:
						case (rdt_uop_i[215-:3])
							3'd4: begin
								if (rdt_uop_i[53 + (((8 * i) + 4) * 2)+:2] != 2'b11)
									src1_t0[((i * 4) * 8) + 7-:8] = 8'h00;
								if (rdt_uop_i[53 + (((8 * i) + 5) * 2)+:2] != 2'b11)
									src1_t0[(((i * 4) + 1) * 8) + 7-:8] = 8'h00;
								if (rdt_uop_i[53 + (((8 * i) + 6) * 2)+:2] != 2'b11)
									src1_t0[(((i * 4) + 2) * 8) + 7-:8] = 8'h00;
								if (rdt_uop_i[53 + (((8 * i) + 7) * 2)+:2] != 2'b11)
									src1_t0[(((i * 4) + 3) * 8) + 7-:8] = 8'h80;
							end
							3'd3: begin
								if (rdt_uop_i[53 + (((8 * i) + 4) * 2)+:2] != 2'b11)
									src1_t0[((i * 4) * 8) + 7-:8] = 8'h00;
								if (rdt_uop_i[53 + (((8 * i) + 5) * 2)+:2] != 2'b11)
									src1_t0[(((i * 4) + 1) * 8) + 7-:8] = 8'h80;
								if (rdt_uop_i[53 + (((8 * i) + 6) * 2)+:2] != 2'b11)
									src1_t0[(((i * 4) + 2) * 8) + 7-:8] = 8'h00;
								if (rdt_uop_i[53 + (((8 * i) + 7) * 2)+:2] != 2'b11)
									src1_t0[(((i * 4) + 3) * 8) + 7-:8] = 8'h80;
							end
							default: begin
								if (rdt_uop_i[53 + (((8 * i) + 4) * 2)+:2] != 2'b11)
									src1_t0[((i * 4) * 8) + 7-:8] = 8'h80;
								if (rdt_uop_i[53 + (((8 * i) + 5) * 2)+:2] != 2'b11)
									src1_t0[(((i * 4) + 1) * 8) + 7-:8] = 8'h80;
								if (rdt_uop_i[53 + (((8 * i) + 6) * 2)+:2] != 2'b11)
									src1_t0[(((i * 4) + 2) * 8) + 7-:8] = 8'h80;
								if (rdt_uop_i[53 + (((8 * i) + 7) * 2)+:2] != 2'b11)
									src1_t0[(((i * 4) + 3) * 8) + 7-:8] = 8'h80;
							end
						endcase
					VREDMIN:
						case (rdt_uop_i[215-:3])
							3'd4: begin
								if (rdt_uop_i[53 + (((8 * i) + 4) * 2)+:2] != 2'b11)
									src1_t0[((i * 4) * 8) + 7-:8] = 8'hff;
								if (rdt_uop_i[53 + (((8 * i) + 5) * 2)+:2] != 2'b11)
									src1_t0[(((i * 4) + 1) * 8) + 7-:8] = 8'hff;
								if (rdt_uop_i[53 + (((8 * i) + 6) * 2)+:2] != 2'b11)
									src1_t0[(((i * 4) + 2) * 8) + 7-:8] = 8'hff;
								if (rdt_uop_i[53 + (((8 * i) + 7) * 2)+:2] != 2'b11)
									src1_t0[(((i * 4) + 3) * 8) + 7-:8] = 8'h7f;
							end
							3'd3: begin
								if (rdt_uop_i[53 + (((8 * i) + 4) * 2)+:2] != 2'b11)
									src1_t0[((i * 4) * 8) + 7-:8] = 8'hff;
								if (rdt_uop_i[53 + (((8 * i) + 5) * 2)+:2] != 2'b11)
									src1_t0[(((i * 4) + 1) * 8) + 7-:8] = 8'h7f;
								if (rdt_uop_i[53 + (((8 * i) + 6) * 2)+:2] != 2'b11)
									src1_t0[(((i * 4) + 2) * 8) + 7-:8] = 8'hff;
								if (rdt_uop_i[53 + (((8 * i) + 7) * 2)+:2] != 2'b11)
									src1_t0[(((i * 4) + 3) * 8) + 7-:8] = 8'h7f;
							end
							default: begin
								if (rdt_uop_i[53 + (((8 * i) + 4) * 2)+:2] != 2'b11)
									src1_t0[((i * 4) * 8) + 7-:8] = 8'h7f;
								if (rdt_uop_i[53 + (((8 * i) + 5) * 2)+:2] != 2'b11)
									src1_t0[(((i * 4) + 1) * 8) + 7-:8] = 8'h7f;
								if (rdt_uop_i[53 + (((8 * i) + 6) * 2)+:2] != 2'b11)
									src1_t0[(((i * 4) + 2) * 8) + 7-:8] = 8'h7f;
								if (rdt_uop_i[53 + (((8 * i) + 7) * 2)+:2] != 2'b11)
									src1_t0[(((i * 4) + 3) * 8) + 7-:8] = 8'h7f;
							end
						endcase
					VREDMINU, VREDAND: begin
						if (rdt_uop_i[53 + (((8 * i) + 4) * 2)+:2] != 2'b11)
							src1_t0[((i * 4) * 8) + 7-:8] = 8'hff;
						if (rdt_uop_i[53 + (((8 * i) + 5) * 2)+:2] != 2'b11)
							src1_t0[(((i * 4) + 1) * 8) + 7-:8] = 8'hff;
						if (rdt_uop_i[53 + (((8 * i) + 6) * 2)+:2] != 2'b11)
							src1_t0[(((i * 4) + 2) * 8) + 7-:8] = 8'hff;
						if (rdt_uop_i[53 + (((8 * i) + 7) * 2)+:2] != 2'b11)
							src1_t0[(((i * 4) + 3) * 8) + 7-:8] = 8'hff;
					end
					default: begin
						if (rdt_uop_i[53 + (((8 * i) + 4) * 2)+:2] != 2'b11)
							src1_t0[((i * 4) * 8) + 7-:8] = 8'h00;
						if (rdt_uop_i[53 + (((8 * i) + 5) * 2)+:2] != 2'b11)
							src1_t0[(((i * 4) + 1) * 8) + 7-:8] = 8'h00;
						if (rdt_uop_i[53 + (((8 * i) + 6) * 2)+:2] != 2'b11)
							src1_t0[(((i * 4) + 2) * 8) + 7-:8] = 8'h00;
						if (rdt_uop_i[53 + (((8 * i) + 7) * 2)+:2] != 2'b11)
							src1_t0[(((i * 4) + 3) * 8) + 7-:8] = 8'h00;
					end
				endcase
			end
		end
	endgenerate
	assign wsum = (rdt_uop_i[501-:6] == VWREDSUMU) || (rdt_uop_i[501-:6] == VWREDSUM);
	cdffr_62329 wsum_h_reg(
		.q_o(wsum_h),
		.d_i(~wsum_h),
		.c_i(trap_flush_rvv_i),
		.e_i((wsum & alu_t0_valid) & alu_t0_ready),
		.clk_i(clk_i),
		.rst_n_i(rst_n_i)
	);
	always @(*) begin
		if (_sv2v_0)
			;
		case (rdt_uop_i[215-:3])
			3'd3: begin : sv2v_autoblock_9
				reg signed [31:0] j;
				for (j = 0; j < 4; j = j + 1)
					begin
						widen_vs2[16 * (2 * j)+:16] = (wsum_h ? rdt_uop_i[149 + (16 * j)+:16] : rdt_uop_i[85 + (16 * j)+:16]);
						widen_vs2[16 * ((2 * j) + 1)+:16] = (rdt_uop_i[501-:6] == VWREDSUM ? (wsum_h ? {16 {rdt_uop_i[148 + (16 * (j + 1))]}} : {16 {rdt_uop_i[84 + (16 * (j + 1))]}}) : {16 {1'sb0}});
						widen_vs2_type[(4 * j) * 2+:2] = (wsum_h ? rdt_uop_i[53 + ((8 + (2 * j)) * 2)+:2] : rdt_uop_i[53 + ((2 * j) * 2)+:2]);
						widen_vs2_type[((4 * j) + 1) * 2+:2] = (wsum_h ? rdt_uop_i[53 + (((8 + (2 * j)) + 1) * 2)+:2] : rdt_uop_i[53 + (((2 * j) + 1) * 2)+:2]);
						widen_vs2_type[((4 * j) + 2) * 2+:2] = (wsum_h ? rdt_uop_i[53 + ((8 + (2 * j)) * 2)+:2] : rdt_uop_i[53 + ((2 * j) * 2)+:2]);
						widen_vs2_type[((4 * j) + 3) * 2+:2] = (wsum_h ? rdt_uop_i[53 + (((8 + (2 * j)) + 1) * 2)+:2] : rdt_uop_i[53 + (((2 * j) + 1) * 2)+:2]);
					end
			end
			default: begin : sv2v_autoblock_10
				reg signed [31:0] j;
				for (j = 0; j < 8; j = j + 1)
					begin
						widen_vs2[8 * (2 * j)+:8] = (wsum_h ? rdt_uop_i[149 + (8 * j)+:8] : rdt_uop_i[85 + (8 * j)+:8]);
						widen_vs2[8 * ((2 * j) + 1)+:8] = (rdt_uop_i[501-:6] == VWREDSUM ? (wsum_h ? {8 {rdt_uop_i[148 + (8 * (j + 1))]}} : {8 {rdt_uop_i[84 + (8 * (j + 1))]}}) : {8 {1'sb0}});
						widen_vs2_type[(2 * j) * 2+:2] = (wsum_h ? rdt_uop_i[53 + ((8 + j) * 2)+:2] : rdt_uop_i[53 + (j * 2)+:2]);
						widen_vs2_type[((2 * j) + 1) * 2+:2] = (wsum_h ? rdt_uop_i[53 + ((8 + j) * 2)+:2] : rdt_uop_i[53 + (j * 2)+:2]);
					end
			end
		endcase
	end
	assign alu_t0_valid = rdt_uop_valid_i & (rdt_uop_ready_o | !wsum_h);
	assign alu_ctrl_t0[50-:32] = rdt_uop_i[542-:32];
	assign alu_ctrl_t0[18-:4] = rdt_uop_i[510-:4];
	assign alu_ctrl_t0[14] = vm_state;
	assign alu_ctrl_t0[13-:6] = rdt_uop_i[501-:6];
	assign alu_ctrl_t0[7-:3] = (vm_ctrl[16-:6] == VWRXUNARY0 ? 3'd3 : rdt_uop_i[47-:3]);
	assign alu_ctrl_t0[4-:3] = (vm_ctrl[16-:6] == VWRXUNARY0 ? 3'd3 : rdt_uop_i[47-:3]);
	assign alu_ctrl_t0[1] = rdt_uop_i[7] & ~wsum_h;
	assign alu_ctrl_t0[0] = (vm_ctrl[16-:6] == VWRXUNARY0 ? vm_last_opr : (wsum ? rdt_uop_i[6] & wsum_h : rdt_uop_i[6]));
	generate
		for (_gv_i_48 = 0; _gv_i_48 < ALU_NUM_T0; _gv_i_48 = _gv_i_48 + 1) begin : gen_alu_t0
			localparam i = _gv_i_48;
			rvv_backend_pmtrdt_unit_reduction_alu #(.ALU_WIDTH(ALU_WIDTH)) u_alu_t0(
				.src1_i(src1_t0[8 * (i * 4)+:32]),
				.src2_i(src2_t0[8 * (i * 4)+:32]),
				.ctrl_i(alu_ctrl_t0),
				.dst_o(dst_t0[8 * (i * 4)+:32])
			);
			edff_59679 rdt_data_t0_reg(
				.q_o(data_t1[8 * (i * 4)+:32]),
				.d_i(dst_t0[8 * (i * 4)+:32]),
				.e_i(alu_t0_valid & alu_t0_ready),
				.clk_i(clk_i),
				.rst_n_i(rst_n_i)
			);
		end
	endgenerate
	assign vs2_m_t0 = (vm_state == 1'd0 ? vs2_m[15:0] : vs2_m_q[15:0]);
	edff_2245F rdt_vs2_m_t0_reg(
		.q_o(vs2_m_t1),
		.d_i(vs2_m_t0),
		.e_i(alu_t0_valid & alu_t0_ready),
		.clk_i(clk_i),
		.rst_n_i(rst_n_i)
	);
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_11
			reg signed [31:0] i;
			for (i = 0; i < M_SUM_NUM; i = i + 1)
				vs2_m_sum_t0[i * 7+:7] = 1'sb0;
		end
		begin : sv2v_autoblock_12
			reg signed [31:0] i;
			for (i = 1; i < M_SUM_NUM; i = i + 1)
				begin : sv2v_autoblock_13
					reg signed [31:0] j;
					for (j = 0; j < VIOTA_STRIDE; j = j + 1)
						vs2_m_sum_t0[i * 7+:7] = vs2_m_sum_t0[i * 7+:7] + vs2_m_t0[((i - 1) * VIOTA_STRIDE) + j];
				end
		end
		begin : sv2v_autoblock_14
			reg signed [31:0] i;
			for (i = 2; i < M_SUM_NUM; i = i + 2)
				vs2_m_sum_t0[i * 7+:7] = vs2_m_sum_t0[i * 7+:7] + vs2_m_sum_t0[(i - 1) * 7+:7];
		end
		begin : sv2v_autoblock_15
			reg signed [31:0] i;
			for (i = 3; i < M_SUM_NUM; i = i + 4)
				vs2_m_sum_t0[i * 7+:7] = vs2_m_sum_t0[i * 7+:7] + vs2_m_sum_t0[(i - 1) * 7+:7];
		end
		begin : sv2v_autoblock_16
			reg signed [31:0] i;
			for (i = 4; i < M_SUM_NUM; i = i + 4)
				vs2_m_sum_t0[i * 7+:7] = vs2_m_sum_t0[i * 7+:7] + vs2_m_sum_t0[(i - 2) * 7+:7];
		end
	end
	edff_3594E rdt_vs2_m_sum_t0_reg(
		.q_o(vs2_m_sum_t1),
		.d_i(vs2_m_sum_t0),
		.e_i(alu_t0_valid & alu_t0_ready),
		.clk_i(clk_i),
		.rst_n_i(rst_n_i)
	);
	handshake_ff_5F6B9 rdt_alu_ctrl_t0_reg(
		.outdata_o(alu_ctrl_t1),
		.outvalid_o(alu_t1_valid),
		.outready_i(alu_t1_ready),
		.indata_i(alu_ctrl_t0),
		.invalid_i(alu_t0_valid),
		.inready_o(alu_t0_ready),
		.c_i(trap_flush_rvv_i),
		.clk_i(clk_i),
		.rst_n_i(rst_n_i)
	);
	assign vs1_t0 = rdt_uop_i[217+:ALU_WIDTH];
	edff_59679 rdt_vs1_t0_reg(
		.q_o(vs1_t1),
		.d_i(vs1_t0),
		.e_i(alu_t0_valid & alu_t0_ready),
		.clk_i(clk_i),
		.rst_n_i(rst_n_i)
	);
	function [31:0] f_mux_rdt_vm;
		input [31:0] vs1_rdt;  // 输入 vs rdt
		input [31:0] pre_res;  // 输入 pre res
		input reg [5:0] funct6;  // 输入 funct
		input reg [0:0] vm_state;  // 输入 vm state
		input first_uop_valid;  // 输入 first uop 有效
		case (funct6)
			VMUNARY0, VWRXUNARY0:
				case (vm_state)
					1'd0: f_mux_rdt_vm = 1'sb0;
					default: f_mux_rdt_vm = pre_res;
				endcase
			default:
				if (first_uop_valid)
					f_mux_rdt_vm = vs1_rdt;
				else
					f_mux_rdt_vm = pre_res;
		endcase
	endfunction
	function automatic [127:0] f_vmsum2src2;
		input [27:0] vs2_m_sum;  // 输入 vs m sum
		input [15:0] vs2_m;  // 输入 vs m
		input reg [2:0] eew;  // 输入 eew
		localparam MIN_ = 1;
		localparam MAX_ = 7;
		reg [111:0] vs2_m_src2;
		reg [127:0] vs2_m_src2_32b;
		reg [127:0] vs2_m_src2_16b;
		reg [127:0] vs2_m_src2_8b;
		begin
			begin : sv2v_autoblock_17
				reg signed [31:0] i;
				for (i = 0; i < M_SUM_NUM; i = i + 1)
					begin
						vs2_m_src2[(i * VIOTA_STRIDE) * 7+:7] = vs2_m_sum[i * 7+:7];
						begin : sv2v_autoblock_18
							reg signed [31:0] j;
							for (j = 1; j < VIOTA_STRIDE; j = j + 1)
								vs2_m_src2[((i * VIOTA_STRIDE) + j) * 7+:7] = vs2_m_src2[(((i * VIOTA_STRIDE) + j) - 1) * 7+:7] + vs2_m[((i * VIOTA_STRIDE) + j) - 1];
						end
					end
			end
			begin : sv2v_autoblock_19
				reg signed [31:0] i;
				for (i = 0; i < 4; i = i + 1)
					begin : sv2v_autoblock_20
						reg signed [31:0] j;
						for (j = 0; j < 1; j = j + 1)
							vs2_m_src2_32b[(i + j) * 32+:32] = {{25 {1'b0}}, vs2_m_src2[((((i * ALU_BYTE) / 4) + j) * 7) + 6-:7]};
					end
			end
			begin : sv2v_autoblock_21
				reg signed [31:0] i;
				for (i = 0; i < 4; i = i + 1)
					begin : sv2v_autoblock_22
						reg signed [31:0] j;
						for (j = 0; j < 2; j = j + 1)
							vs2_m_src2_16b[((i * 2) + j) * 16+:16] = {{9 {1'b0}}, vs2_m_src2[((((i * ALU_BYTE) / 2) + j) * 7) + 6-:7]};
					end
			end
			begin : sv2v_autoblock_23
				reg signed [31:0] i;
				for (i = 0; i < 4; i = i + 1)
					begin : sv2v_autoblock_24
						reg signed [31:0] j;
						for (j = 0; j < ALU_BYTE; j = j + 1)
							vs2_m_src2_8b[((i * 4) + j) * 8+:8] = {{MIN_ {1'b0}}, vs2_m_src2[(((i * ALU_BYTE) + j) * 7) + 6-:MAX_]};
					end
			end
			case (eew)
				3'd4: f_vmsum2src2 = vs2_m_src2_32b;
				3'd3: f_vmsum2src2 = vs2_m_src2_16b;
				default: f_vmsum2src2 = vs2_m_src2_8b;
			endcase
		end
	endfunction
	generate
		if (1) begin : genblk3
			for (_gv_i_48 = 0; _gv_i_48 < ALU_NUM_T1; _gv_i_48 = _gv_i_48 + 1) begin : gen_alu_t1
				localparam i = _gv_i_48;
				always @(*) begin
					if (_sv2v_0)
						;
					src2_t1[((i * 4) * 8) + 7-:8] = data_t1[(((2 * i) * 4) * 8) + 7-:8];
					src2_t1[(((i * 4) + 1) * 8) + 7-:8] = data_t1[((((2 * i) * 4) + 1) * 8) + 7-:8];
					src2_t1[(((i * 4) + 2) * 8) + 7-:8] = data_t1[((((2 * i) * 4) + 2) * 8) + 7-:8];
					src2_t1[(((i * 4) + 3) * 8) + 7-:8] = data_t1[((((2 * i) * 4) + 3) * 8) + 7-:8];
				end
				always @(*) begin
					if (_sv2v_0)
						;
					src1_t1[((i * 4) * 8) + 7-:8] = data_t1[((((2 * i) + 1) * 4) * 8) + 7-:8];
					src1_t1[(((i * 4) + 1) * 8) + 7-:8] = data_t1[(((((2 * i) + 1) * 4) + 1) * 8) + 7-:8];
					src1_t1[(((i * 4) + 2) * 8) + 7-:8] = data_t1[(((((2 * i) + 1) * 4) + 2) * 8) + 7-:8];
					src1_t1[(((i * 4) + 3) * 8) + 7-:8] = data_t1[(((((2 * i) + 1) * 4) + 3) * 8) + 7-:8];
				end
				rvv_backend_pmtrdt_unit_reduction_alu #(.ALU_WIDTH(ALU_WIDTH)) u_alu_t1(
					.src1_i(src1_t1[8 * (i * 4)+:32]),
					.src2_i(src2_t1[8 * (i * 4)+:32]),
					.ctrl_i(alu_ctrl_t1),
					.dst_o(dst_t1[8 * (i * 4)+:32])
				);
				edff_59679 rdt_data_t1_reg(
					.q_o(data_t2[8 * (i * 4)+:32]),
					.d_i(dst_t1[8 * (i * 4)+:32]),
					.e_i(alu_t1_valid & alu_t1_ready),
					.clk_i(clk_i),
					.rst_n_i(rst_n_i)
				);
			end
			edff_2245F rdt_vs2_m_t1_reg(
				.q_o(vs2_m_t2),
				.d_i(vs2_m_t1),
				.e_i(alu_t1_valid & alu_t1_ready),
				.clk_i(clk_i),
				.rst_n_i(rst_n_i)
			);
			always @(*) begin
				if (_sv2v_0)
					;
				begin : sv2v_autoblock_25
					reg signed [31:0] i;
					for (i = 0; i < M_SUM_NUM; i = i + 1)
						vs2_m_sum_t1_tmp[i * 7+:7] = vs2_m_sum_t1[i * 7+:7];
				end
				begin : sv2v_autoblock_26
					reg signed [31:0] i;
					for (i = 4; i < M_SUM_NUM; i = i + 8)
						begin : sv2v_autoblock_27
							reg signed [31:0] j;
							for (j = 1; j < 4; j = j + 1)
								vs2_m_sum_t1_tmp[(i + j) * 7+:7] = vs2_m_sum_t1[(i + j) * 7+:7] + vs2_m_sum_t1[i * 7+:7];
						end
				end
				begin : sv2v_autoblock_28
					reg signed [31:0] i;
					for (i = 8; i < M_SUM_NUM; i = i + 8)
						vs2_m_sum_t1_tmp[i * 7+:7] = vs2_m_sum_t1[i * 7+:7] + vs2_m_sum_t1[(i - 4) * 7+:7];
				end
			end
			edff_3594E rdt_vs2_m_sum_t1_reg(
				.q_o(vs2_m_sum_t2),
				.d_i(vs2_m_sum_t1_tmp),
				.e_i(alu_t1_valid & alu_t1_ready),
				.clk_i(clk_i),
				.rst_n_i(rst_n_i)
			);
			handshake_ff_5F6B9 rdt_alu_ctrl_t1_reg(
				.outdata_o(alu_ctrl_t2),
				.outvalid_o(alu_t2_valid),
				.outready_i(alu_t2_ready),
				.indata_i(alu_ctrl_t1),
				.invalid_i(alu_t1_valid),
				.inready_o(alu_t1_ready),
				.c_i(trap_flush_rvv_i),
				.clk_i(clk_i),
				.rst_n_i(rst_n_i)
			);
			edff_59679 rdt_vs1_t1_reg(
				.q_o(vs1_t2),
				.d_i(vs1_t1),
				.e_i(alu_t1_valid & alu_t1_ready),
				.clk_i(clk_i),
				.rst_n_i(rst_n_i)
			);
		end
		if (1) begin : genblk8
			assign rdt_vs2 = data_t2[0+:32];
			assign rdt_vs1 = vs1_rdt_vm_t2;
			assign alu_ctrl = alu_ctrl_t2;
			assign alu_ctrl_valid = alu_t2_valid;
			assign alu_t2_ready = rdt_res_ready_i;
			assign viota_src2 = viota_src2_t2;
			assign vs1_rdt_vm_t1 = f_mux_rdt_vm(vs1_t1, rdt_pre_dst, alu_ctrl_t1[13-:6], alu_ctrl_t1[14], alu_ctrl_t1[1]);
			edff_3770F rdt_vs1_vm_t1_reg(
				.q_o(vs1_rdt_vm_t2),
				.d_i(vs1_rdt_vm_t1),
				.e_i(alu_t1_valid & alu_t1_ready),
				.clk_i(clk_i),
				.rst_n_i(rst_n_i)
			);
			assign viota_src2_t1 = f_vmsum2src2(vs2_m_sum_t1, vs2_m_t1, alu_ctrl_t1[7-:3]);
			edff_2E585 viota_src2_t1_reg(
				.q_o(viota_src2_t2),
				.d_i(viota_src2_t1),
				.e_i(alu_t1_valid & alu_t1_ready),
				.clk_i(clk_i),
				.rst_n_i(rst_n_i)
			);
		end
	endgenerate
	assign rdt_vs2_32b = rdt_vs2;
	assign rdt_vs1_32b = rdt_vs1;
	rvv_backend_pmtrdt_unit_reduction_alu #(.ALU_WIDTH(32)) u_alu_dst_32b(
		.src1_i(rdt_vs2_32b),
		.src2_i(rdt_vs1_32b),
		.ctrl_i(alu_ctrl),
		.dst_o(dst_32b)
	);
	rvv_backend_pmtrdt_unit_reduction_alu #(.ALU_WIDTH(16)) u_alu_16b(
		.src1_i(rdt_vs2_32b[15:0]),
		.src2_i(rdt_vs2_32b[31:16]),
		.ctrl_i(alu_ctrl),
		.dst_o(rdt_vs2_16b)
	);
	assign rdt_vs1_16b = rdt_vs1[0+:16];
	rvv_backend_pmtrdt_unit_reduction_alu #(.ALU_WIDTH(16)) u_alu_dst_16b(
		.src1_i(rdt_vs2_16b),
		.src2_i(rdt_vs1_16b),
		.ctrl_i(alu_ctrl),
		.dst_o(dst_16b)
	);
	rvv_backend_pmtrdt_unit_reduction_alu #(.ALU_WIDTH(8)) u_alu_8b_0(
		.src1_i(rdt_vs2_32b[7:0]),
		.src2_i(rdt_vs2_32b[15:8]),
		.ctrl_i(alu_ctrl),
		.dst_o(rdt_src2_8b)
	);
	rvv_backend_pmtrdt_unit_reduction_alu #(.ALU_WIDTH(8)) u_alu_8b_1(
		.src1_i(rdt_vs2_32b[23:16]),
		.src2_i(rdt_vs2_32b[31:24]),
		.ctrl_i(alu_ctrl),
		.dst_o(rdt_src1_8b)
	);
	rvv_backend_pmtrdt_unit_reduction_alu #(.ALU_WIDTH(8)) u_alu_8b_2(
		.src1_i(rdt_src2_8b),
		.src2_i(rdt_src1_8b),
		.ctrl_i(alu_ctrl),
		.dst_o(rdt_vs2_8b)
	);
	assign rdt_vs1_8b = rdt_vs1[0+:8];
	rvv_backend_pmtrdt_unit_reduction_alu #(.ALU_WIDTH(8)) u_alu_dst_8b(
		.src1_i(rdt_vs2_8b),
		.src2_i(rdt_vs1_8b),
		.ctrl_i(alu_ctrl),
		.dst_o(dst_8b)
	);
	always @(*) begin
		if (_sv2v_0)
			;
		case (alu_ctrl[7-:3])
			3'd4: rdt_dst = {dst_32b};
			3'd3: rdt_dst = {{16 {1'b0}}, dst_16b};
			default: rdt_dst = {{24 {1'b0}}, dst_8b};
		endcase
	end
	localparam VREDMAXU = 6'b000110;
	always @(*) begin
		if (_sv2v_0)
			;
		case (alu_ctrl[13-:6])
			VREDMAXU, VREDMAX, VREDMINU, VREDMIN:
				case (alu_ctrl[7-:3])
					3'd4: rdt_pre_dst = {dst_32b};
					3'd3: rdt_pre_dst = {2 {dst_16b}};
					default: rdt_pre_dst = {4 {dst_8b}};
				endcase
			VREDAND:
				case (alu_ctrl[7-:3])
					3'd4: rdt_pre_dst = {dst_32b};
					3'd3: rdt_pre_dst = {{16 {1'b1}}, dst_16b};
					default: rdt_pre_dst = {{24 {1'b1}}, dst_8b};
				endcase
			default:
				case (alu_ctrl[7-:3])
					3'd4: rdt_pre_dst = {dst_32b};
					3'd3: rdt_pre_dst = {{16 {1'b0}}, dst_16b};
					default: rdt_pre_dst = {{24 {1'b0}}, dst_8b};
				endcase
		endcase
	end
	function [31:0] f_rdtsum2src1;
		input [31:0] sum;  // 输入 sum
		input reg [2:0] eew;  // 输入 eew
		case (eew)
			3'd4: f_rdtsum2src1 = {sum[0+:32]};
			3'd3: f_rdtsum2src1 = {2 {sum[0+:16]}};
			default: f_rdtsum2src1 = {ALU_BYTE {sum[0+:8]}};
		endcase
	endfunction
	assign viota_src1 = f_rdtsum2src1(rdt_vs1, alu_ctrl[7-:3]);
	function [15:0] f_cout2cin;
		input [15:0] cout;  // 输入 cout
		input reg [2:0] eew;  // 输入 eew
		reg signed [31:0] i;
		for (i = 0; i < 4; i = i + 1)
			begin
				f_cout2cin[i * 4] = 1'b0;
				case (eew)
					3'd4: begin : sv2v_autoblock_29
						reg signed [31:0] j;
						for (j = 1; j < ALU_BYTE; j = j + 1)
							f_cout2cin[(i * 4) + j] = ((j % 4) == 0 ? 1'b0 : cout[(i * 4) + (j - 1)]);
					end
					3'd3: begin : sv2v_autoblock_30
						reg signed [31:0] j;
						for (j = 1; j < ALU_BYTE; j = j + 1)
							f_cout2cin[(i * 4) + j] = ((j % 2) == 0 ? 1'b0 : cout[(i * 4) + (j - 1)]);
					end
					default: begin : sv2v_autoblock_31
						reg signed [31:0] j;
						for (j = 1; j < ALU_BYTE; j = j + 1)
							f_cout2cin[(i * 4) + j] = 1'b0;
					end
				endcase
			end
	endfunction
	assign viota_cin = f_cout2cin(viota_cout, alu_ctrl[7-:3]);
	generate
		for (_gv_i_48 = 0; _gv_i_48 < 4; _gv_i_48 = _gv_i_48 + 1) begin : gen_viota_res
			localparam i = _gv_i_48;
			adder #(
				.ADD_NUM(ALU_BYTE),
				.ADD_WIDTH(8)
			) u_adder(
				.a_i(viota_src1),
				.b_i(viota_src2[8 * (i * 4)+:32]),
				.cin_i(viota_cin[i * 4+:4]),
				.sum_o(viota_dst[8 * (i * 4)+:32]),
				.cout_o(viota_cout[i * 4+:4])
			);
		end
	endgenerate
	always @(*) begin
		if (_sv2v_0)
			;
		rdt_res_o[260-:32] = alu_ctrl[50-:32];
		rdt_res_o[228-:4] = alu_ctrl[18-:4];
		case (alu_ctrl[13-:6])
			VMUNARY0: rdt_res_o[224-:128] = viota_dst;
			default: rdt_res_o[224-:128] = {{96 {1'b0}}, rdt_dst};
		endcase
		rdt_res_o[96] = rdt_res_valid_o;
		rdt_res_o[95-:16] = 1'sb0;
		rdt_res_o[79-:80] = 1'sb0;
	end
	always @(*) begin
		if (_sv2v_0)
			;
		case (rdt_uop_i[501-:6])
			VWRXUNARY0: rdt_uop_ready_o = vm_last_opr & alu_t0_ready;
			VWREDSUMU, VWREDSUM: rdt_uop_ready_o = wsum_h & alu_t0_ready;
			default: rdt_uop_ready_o = alu_t0_ready;
		endcase
	end
	always @(*) begin
		if (_sv2v_0)
			;
		case (alu_ctrl[13-:6])
			VMUNARY0: rdt_res_valid_o = alu_ctrl_valid;
			default: rdt_res_valid_o = alu_ctrl[0] & alu_ctrl_valid;
		endcase
	end
	initial _sv2v_0 = 0;
endmodule
