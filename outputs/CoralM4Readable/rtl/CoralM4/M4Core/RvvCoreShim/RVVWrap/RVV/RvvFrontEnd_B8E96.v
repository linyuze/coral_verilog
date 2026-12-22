// 跟踪 vtype、vl 和指令接收状态，将配置与对应向量指令一同送出。
// 原始实现  hdl/verilog/rvv/design/RvvFrontEnd.sv
// 直接子实例  Aligner_A2951 ×1
// CoralNPU M4 | RvvFrontEnd_B8E96 | SV → Verilog
module RvvFrontEnd_B8E96 (
	clk_i,
	rstn_i,
	vstart_i,
	vstart_valid_i,
	vxrm_i,
	vxsat_i,
	frm_i,
	flush_i,
	lsu_vl_update_valid_i,
	lsu_vl_update_data_i,
	inst_valid_i,
	inst_data_i,
	inst_ready_o,
	reg_read_valid_i,
	reg_read_data_i,
	freg_read_data_i,
	reg_write_valid_o,
	reg_write_addr_o,
	reg_write_data_o,
	cmd_valid_o,
	cmd_data_o,
	queue_capacity_i,
	queue_capacity_o,
	trap_valid_o,
	trap_data_o,
	config_state_valid_o,
	config_state_o,
	vme_mtype_valid_o,
	vme_mtype_data_o,
	vme_mtype_tag_o
);
	reg _sv2v_0;
	parameter N = 4;
	parameter CAPACITYBITS = $clog2((2 * N) + 1);
	parameter REDUCE_LMUL = 1;
	input clk_i;  // 输入 时钟
	input rstn_i;  // 输入 复位
	input wire [6:0] vstart_i;  // 输入 vstart
	input wire vstart_valid_i;  // 输入 有效
	input wire [1:0] vxrm_i;  // 输入 vxrm
	input wire [0:0] vxsat_i;  // 输入 vxsat
	input wire [2:0] frm_i;  // 输入 frm
	input wire flush_i;  // 输入 冲刷
	input wire lsu_vl_update_valid_i;  // 输入 访存单元 vl 有效
	input wire [7:0] lsu_vl_update_data_i;  // 输入 访存单元 vl 数据
	input wire [N - 1:0] inst_valid_i;  // 输入 指令 有效
	input wire [(N * 63) - 1:0] inst_data_i;  // 输入 指令 数据
	output wire [N - 1:0] inst_ready_o;  // 输出 指令 就绪
	input wire [(2 * N) - 1:0] reg_read_valid_i;  // 输入 reg 读 有效
	input wire [((2 * N) * 32) - 1:0] reg_read_data_i;  // 输入 reg 读 数据
	input wire [(N * 32) - 1:0] freg_read_data_i;  // 输入 浮点寄存器堆 读 数据
	output reg [N - 1:0] reg_write_valid_o;  // 输出 reg 写 有效
	output reg [(N * 5) - 1:0] reg_write_addr_o;  // 输出 reg 写 地址
	output reg [(N * 32) - 1:0] reg_write_data_o;  // 输出 reg 写 数据
	output wire [N - 1:0] cmd_valid_o;  // 输出 cmd 有效
	output wire [(N * 148) - 1:0] cmd_data_o;  // 输出 cmd 数据
	input wire [CAPACITYBITS - 1:0] queue_capacity_i;  // 输入 队列
	output wire [CAPACITYBITS - 1:0] queue_capacity_o;  // 输出 队列
	output wire trap_valid_o;  // 输出 陷阱 有效
	output wire [62:0] trap_data_o;  // 输出 陷阱 数据
	output wire config_state_valid_o;  // 输出 配置 state 有效
	output wire [52:0] config_state_o;  // 输出 配置 state
	output reg [N - 1:0] vme_mtype_valid_o;  // 输出 矩阵单元 mtype 有效
	output reg [(N * 32) - 1:0] vme_mtype_data_o;  // 输出 矩阵单元 mtype 数据
	output reg [(N * 4) - 1:0] vme_mtype_tag_o;  // 输出 矩阵单元 mtype 标签
	localparam COUNTBITS = $clog2(N + 1);
	wire vill;
	reg [52:0] config_state_q;
	reg [N - 1:0] valid_inst_q;
	reg [COUNTBITS - 1:0] valid_inst_count_q;
	reg [62:0] inst_q [N - 1:0];
	reg config_state_reduction;
	always @(*) begin
		if (_sv2v_0)
			;
		config_state_reduction = 1;
		begin : sv2v_autoblock_1
			reg signed [31:0] i;
			for (i = 0; i < N; i = i + 1)
				config_state_reduction = config_state_reduction & !valid_inst_q[i];
		end
	end
	assign config_state_valid_o = config_state_reduction;
	assign config_state_o = config_state_q;
	reg [CAPACITYBITS - 1:0] queue_capacity;
	assign queue_capacity_o = queue_capacity;
	function automatic [CAPACITYBITS - 1:0] sv2v_cast_1BDC1;
		input reg [CAPACITYBITS - 1:0] inp;  // 输入 inp
		sv2v_cast_1BDC1 = inp;
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		queue_capacity = queue_capacity_i - sv2v_cast_1BDC1(valid_inst_count_q);
	end
	genvar _gv_gi_1;
	generate
		for (_gv_gi_1 = 0; _gv_gi_1 < N; _gv_gi_1 = _gv_gi_1 + 1) begin : g_ready
			localparam gi = _gv_gi_1;
			assign inst_ready_o[gi] = sv2v_cast_1BDC1(gi) < queue_capacity;
		end
	endgenerate
	reg inst_accepted [N - 1:0];
	reg [COUNTBITS - 1:0] valid_inst_count_d;
	function automatic [COUNTBITS - 1:0] sv2v_cast_D8083;
		input reg [COUNTBITS - 1:0] inp;  // 输入 inp
		sv2v_cast_D8083 = inp;
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		valid_inst_count_d = 0;
		begin : sv2v_autoblock_2
			reg signed [31:0] i;
			for (i = 0; i < N; i = i + 1)
				begin
					inst_accepted[i] = inst_ready_o[i] && inst_valid_i[i];
					valid_inst_count_d = valid_inst_count_d + sv2v_cast_D8083(inst_accepted[i]);
				end
		end
	end
	always @(posedge clk_i or negedge rstn_i)
		if (!rstn_i) begin
			begin : sv2v_autoblock_3
				reg signed [31:0] i;
				for (i = 0; i < N; i = i + 1)
					valid_inst_q[i] <= 0;
			end
			valid_inst_count_q <= 0;
		end
		else if (flush_i) begin
			begin : sv2v_autoblock_4
				reg signed [31:0] i;
				for (i = 0; i < N; i = i + 1)
					valid_inst_q[i] <= 0;
			end
			valid_inst_count_q <= 0;
		end
		else begin
			begin : sv2v_autoblock_5
				reg signed [31:0] i;
				for (i = 0; i < N; i = i + 1)
					valid_inst_q[i] <= inst_accepted[i];
			end
			valid_inst_count_q <= valid_inst_count_d;
		end
	always @(posedge clk_i) begin : sv2v_autoblock_6
		reg signed [31:0] i;
		for (i = 0; i < N; i = i + 1)
			inst_q[i] <= (inst_accepted[i] ? inst_data_i[i * 63+:63] : inst_q[i]);
	end
	reg [52:0] inst_config_state [N:0];
	reg [31:0] avl [N - 1:0];
	reg [31:0] vlmax [N - 1:0];
	reg vconfig_change [N - 1:0];
	reg setvl_reserved_bits [N - 1:0];
	localparam [13:0] TILE_EDGE_DIM = 14'd16;
	reg mset_writes_rd [N - 1:0];
	reg [31:0] mset_rd_data [N - 1:0];
	reg mset_illegal_trap [N - 1:0];
	reg is_msettn [N - 1:0];
	reg is_msettype [N - 1:0];
	function automatic [2:0] compute_reduced_lmul;
		input reg [2:0] sew;  // 输入 sew
		input reg [7:0] vl;  // 输入 vl
		input reg [2:0] default_lmul;  // 输入 lmul
		reg [7:0] vl_m1;
		begin
			compute_reduced_lmul = default_lmul;
			vl_m1 = (vl == 8'b00000000 ? 8'b00000000 : vl - 8'b00000001);
			(* full_case, parallel_case *)
			case (sew)
				3'd0:
					if (vl_m1[6+:2] != 'b0)
						compute_reduced_lmul = 3'd3;
					else if (vl_m1[5] == 'b1)
						compute_reduced_lmul = 3'd2;
					else if (vl_m1[4] == 'b1)
						compute_reduced_lmul = 3'd1;
					else if (vl_m1[3] == 'b1)
						compute_reduced_lmul = 3'd0;
					else if (vl_m1[2] == 'b1)
						compute_reduced_lmul = 3'd7;
					else
						compute_reduced_lmul = 3'd6;
				3'd1:
					if (vl_m1[5+:2] != 'b0)
						compute_reduced_lmul = 3'd3;
					else if (vl_m1[4] == 'b1)
						compute_reduced_lmul = 3'd2;
					else if (vl_m1[3] == 'b1)
						compute_reduced_lmul = 3'd1;
					else if (vl_m1[2] == 'b1)
						compute_reduced_lmul = 3'd0;
					else if (vl_m1[1] == 'b1)
						compute_reduced_lmul = 3'd7;
					else
						compute_reduced_lmul = 3'd6;
				3'd2:
					if (vl_m1[4+:2] != 'b0)
						compute_reduced_lmul = 3'd3;
					else if (vl_m1[3] == 'b1)
						compute_reduced_lmul = 3'd2;
					else if (vl_m1[2] == 'b1)
						compute_reduced_lmul = 3'd1;
					else if (vl_m1[1] == 'b1)
						compute_reduced_lmul = 3'd0;
					else if (vl_m1[0] == 'b1)
						compute_reduced_lmul = 3'd7;
					else
						compute_reduced_lmul = 3'd6;
			endcase
		end
	endfunction
	function automatic [2:0] sv2v_cast_3;
		input reg [2:0] inp;  // 输入 inp
		sv2v_cast_3 = inp;
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		inst_config_state[0] = config_state_q;
		if (vstart_valid_i)
			inst_config_state[0][43-:7] = vstart_i;
		inst_config_state[0][34-:2] = vxrm_i;
		inst_config_state[0][32] = vxsat_i;
		inst_config_state[0][31-:3] = frm_i;
		begin : sv2v_autoblock_7
			reg signed [31:0] i;
			for (i = 0; i < N; i = i + 1)
				begin
					inst_config_state[i + 1] = inst_config_state[i];
					if (valid_inst_q[i])
						inst_config_state[i + 1][43-:7] = 0;
					avl[i] = 0;
					vlmax[i] = 0;
					vconfig_change[i] = 0;
					setvl_reserved_bits[i] = 0;
					mset_writes_rd[i] = 0;
					mset_rd_data[i] = 0;
					mset_illegal_trap[i] = 0;
					is_msettn[i] = 0;
					is_msettype[i] = 0;
					if ((valid_inst_q[i] && (inst_q[i][26-:2] == 2'd2)) && (inst_q[i][7:5] == 3'b111)) begin
						if (inst_q[i][24] == 0) begin
							(* full_case, parallel_case *)
							case (inst_q[i][12:8])
								0:
									(* full_case, parallel_case *)
									case (inst_q[i][4:0])
										0: avl[i] = inst_config_state[i][51-:8];
										default: avl[i] = 32'hffffffff;
									endcase
								default: avl[i] = reg_read_data_i[(2 * i) * 32+:32];
							endcase
							inst_config_state[i + 1][22-:3] = inst_q[i][15:13];
							inst_config_state[i + 1][28-:3] = inst_q[i][18:16];
							inst_config_state[i + 1][35] = inst_q[i][19];
							inst_config_state[i + 1][36] = inst_q[i][20];
							setvl_reserved_bits[i] = |inst_q[i][23:22];
							inst_config_state[i + 1][18-:2] = 2'b00;
							inst_config_state[i + 1][2-:3] = 3'b000;
							inst_config_state[i + 1][16-:14] = 14'd0;
							inst_config_state[i + 1][19] = inst_q[i][21];
							vconfig_change[i] = 1;
						end
						else if (inst_q[i][24:23] == 2'b11) begin
							avl[i] = {{3 {1'b0}}, inst_q[i][12:8]};
							inst_config_state[i + 1][22-:3] = inst_q[i][15:13];
							inst_config_state[i + 1][28-:3] = inst_q[i][18:16];
							inst_config_state[i + 1][35] = inst_q[i][19];
							inst_config_state[i + 1][36] = inst_q[i][20];
							setvl_reserved_bits[i] = inst_q[i][22];
							inst_config_state[i + 1][18-:2] = 2'b00;
							inst_config_state[i + 1][2-:3] = 3'b000;
							inst_config_state[i + 1][16-:14] = 14'd0;
							inst_config_state[i + 1][19] = inst_q[i][21];
							vconfig_change[i] = 1;
						end
						else if (inst_q[i][24:18] == 7'b1000000) begin
							(* full_case, parallel_case *)
							case (inst_q[i][12:8])
								0:
									(* full_case, parallel_case *)
									case (inst_q[i][4:0])
										0: avl[i] = inst_config_state[i][51-:8];
										default: avl[i] = 32'hffffffff;
									endcase
								default: avl[i] = reg_read_data_i[(2 * i) * 32+:32];
							endcase
							inst_config_state[i + 1][22-:3] = sv2v_cast_3(reg_read_data_i[(((2 * i) + 1) * 32) + 2-:3]);
							inst_config_state[i + 1][28-:3] = sv2v_cast_3(reg_read_data_i[(((2 * i) + 1) * 32) + 5-:3]);
							inst_config_state[i + 1][35] = reg_read_data_i[(((2 * i) + 1) * 32) + 6];
							inst_config_state[i + 1][36] = reg_read_data_i[(((2 * i) + 1) * 32) + 7];
							setvl_reserved_bits[i] = |reg_read_data_i[(((2 * i) + 1) * 32) + 31-:23];
							inst_config_state[i + 1][18-:2] = 2'b00;
							inst_config_state[i + 1][2-:3] = 3'b000;
							inst_config_state[i + 1][16-:14] = 14'd0;
							inst_config_state[i + 1][19] = reg_read_data_i[(((2 * i) + 1) * 32) + 8];
							vconfig_change[i] = 1;
						end
						else if ((inst_q[i][24:18] == 7'b1000010) && (inst_q[i][4:0] == 5'b00000)) begin
							inst_config_state[i + 1][18-:2] = reg_read_data_i[((2 * i) * 32) + 1-:2];
							inst_config_state[i + 1][28-:3] = sv2v_cast_3(reg_read_data_i[(((2 * i) + 1) * 32) + 5-:3]);
							inst_config_state[i + 1][19] = reg_read_data_i[(((2 * i) + 1) * 32) + 8];
							setvl_reserved_bits[i] = |reg_read_data_i[(((2 * i) + 1) * 32) + 31-:23];
							if (reg_read_data_i[((2 * i) * 32) + 1-:2] != 2'b00) begin
								setvl_reserved_bits[i] = setvl_reserved_bits[i] | ((|reg_read_data_i[((2 * i) * 32) + 31-:8] || |reg_read_data_i[((2 * i) * 32) + 9-:2]) || |reg_read_data_i[((2 * i) * 32) + 4-:3]);
								inst_config_state[i + 1][35] = 1'b1;
								inst_config_state[i + 1][36] = 1'b1;
								(* full_case, parallel_case *)
								case (inst_config_state[i + 1][28-:3])
									3'd0: begin
										inst_config_state[i + 1][22-:3] = 3'd0;
										inst_config_state[i + 1][2-:3] = (reg_read_data_i[((2 * i) * 32) + 7-:3] > 3'd4 ? 3'd4 : reg_read_data_i[((2 * i) * 32) + 7-:3]);
									end
									3'd1: begin
										inst_config_state[i + 1][22-:3] = 3'd1;
										inst_config_state[i + 1][2-:3] = (reg_read_data_i[((2 * i) * 32) + 7-:3] > 3'd2 ? 3'd2 : reg_read_data_i[((2 * i) * 32) + 7-:3]);
									end
									3'd2: begin
										inst_config_state[i + 1][22-:3] = 3'd2;
										inst_config_state[i + 1][2-:3] = (reg_read_data_i[((2 * i) * 32) + 7-:3] > 3'd1 ? 3'd1 : reg_read_data_i[((2 * i) * 32) + 7-:3]);
									end
									default: begin
										inst_config_state[i + 1][22-:3] = 3'd4;
										inst_config_state[i + 1][2-:3] = 3'd0;
									end
								endcase
								inst_config_state[i + 1][16-:14] = (reg_read_data_i[((2 * i) * 32) + 23-:14] > TILE_EDGE_DIM ? TILE_EDGE_DIM : reg_read_data_i[((2 * i) * 32) + 23-:14]);
							end
							else begin
								inst_config_state[i + 1][2-:3] = 3'b000;
								inst_config_state[i + 1][16-:14] = 14'd0;
								inst_config_state[i + 1][22-:3] = sv2v_cast_3(reg_read_data_i[(((2 * i) + 1) * 32) + 2-:3]);
								inst_config_state[i + 1][35] = reg_read_data_i[(((2 * i) + 1) * 32) + 6];
								inst_config_state[i + 1][36] = reg_read_data_i[(((2 * i) + 1) * 32) + 7];
							end
							vconfig_change[i] = 1;
							is_msettype[i] = 1;
						end
						else if (((((inst_q[i][24:22] == 3'b100) && (inst_q[i][20:18] == 3'b100)) && (inst_q[i][15:13] == 3'b100)) && (inst_q[i][12:10] == 3'b000)) && (inst_q[i][4:0] == 5'b00000)) begin
							inst_config_state[i + 1][18-:2] = inst_q[i][9:8];
							inst_config_state[i + 1][2-:3] = 3'b000;
							inst_config_state[i + 1][16-:14] = 14'd0;
							inst_config_state[i + 1][28-:3] = sv2v_cast_3({1'b0, inst_q[i][17:16]});
							inst_config_state[i + 1][19] = inst_q[i][21];
							if (inst_q[i][9:8] != 2'b00) begin
								inst_config_state[i + 1][35] = 1'b1;
								inst_config_state[i + 1][36] = 1'b1;
								(* full_case, parallel_case *)
								case (inst_config_state[i + 1][28-:3])
									3'd0: inst_config_state[i + 1][22-:3] = 3'd0;
									3'd1: inst_config_state[i + 1][22-:3] = 3'd1;
									3'd2: inst_config_state[i + 1][22-:3] = 3'd2;
									default: inst_config_state[i + 1][22-:3] = 3'd4;
								endcase
							end
							else begin
								inst_config_state[i + 1][22-:3] = 3'd0;
								inst_config_state[i + 1][35] = 1'b0;
								inst_config_state[i + 1][36] = 1'b0;
							end
							vconfig_change[i] = 1;
							is_msettype[i] = 1;
						end
						else if ((inst_q[i][24:18] == 7'b1000100) && (inst_q[i][17:15] == 3'b000))
							(* full_case, parallel_case *)
							case (inst_q[i][14:13])
								2'b00: begin
									if (inst_config_state[i][18-:2] == 2'b00)
										(* full_case, parallel_case *)
										case (inst_q[i][12:8])
											0:
												(* full_case, parallel_case *)
												case (inst_q[i][4:0])
													0: avl[i] = inst_config_state[i][51-:8];
													default: avl[i] = 32'hffffffff;
												endcase
											default: avl[i] = reg_read_data_i[(2 * i) * 32+:32];
										endcase
									else
										avl[i] = reg_read_data_i[(2 * i) * 32+:32];
									vconfig_change[i] = 1;
									is_msettn[i] = 1;
								end
								2'b01:
									if (inst_config_state[i][18-:2] == 2'b00) begin
										mset_illegal_trap[i] = 1'b1;
										inst_config_state[i + 1][16-:14] = 14'd0;
										inst_config_state[i + 1][2-:3] = 3'd0;
									end
									else begin : sv2v_autoblock_8
										reg [13:0] msettm_new_tm;
										msettm_new_tm = (reg_read_data_i[(2 * i) * 32+:32] > (32'h00000010) ? TILE_EDGE_DIM : reg_read_data_i[((2 * i) * 32) + 13-:14]);
										inst_config_state[i + 1][16-:14] = msettm_new_tm;
										mset_writes_rd[i] = 1;
										mset_rd_data[i] = {18'd0, msettm_new_tm};
									end
								2'b10:
									if (inst_config_state[i][18-:2] == 2'b00) begin
										mset_illegal_trap[i] = 1'b1;
										inst_config_state[i + 1][16-:14] = 14'd0;
										inst_config_state[i + 1][2-:3] = 3'd0;
									end
									else begin : sv2v_autoblock_9
										reg [2:0] kmax;
										reg [2:0] msettk_new_tk;
										(* full_case, parallel_case *)
										case (inst_config_state[i + 1][28-:3])
											3'd0: kmax = 3'd4;
											3'd1: kmax = 3'd2;
											3'd2: kmax = 3'd1;
											default: kmax = 3'd0;
										endcase
										msettk_new_tk = (reg_read_data_i[(2 * i) * 32+:32] > {29'd0, kmax} ? kmax : reg_read_data_i[((2 * i) * 32) + 2-:3]);
										inst_config_state[i + 1][2-:3] = msettk_new_tk;
										mset_writes_rd[i] = 1;
										mset_rd_data[i] = {29'd0, msettk_new_tk};
									end
								default:
									;
							endcase
					end
					if (vconfig_change[i]) begin
						inst_config_state[i + 1][43-:7] = 0;
						(* full_case, parallel_case *)
						case (inst_config_state[i + 1][28-:3])
							3'd0:
								(* full_case, parallel_case *)
								case (inst_config_state[i + 1][22-:3])
									3'd4: inst_config_state[i + 1][52] = 1;
									3'd5: inst_config_state[i + 1][52] = 1;
									default: inst_config_state[i + 1][52] = 0;
								endcase
							3'd1:
								(* full_case, parallel_case *)
								case (inst_config_state[i + 1][22-:3])
									3'd4: inst_config_state[i + 1][52] = 1;
									3'd5: inst_config_state[i + 1][52] = 1;
									3'd6: inst_config_state[i + 1][52] = 1;
									default: inst_config_state[i + 1][52] = 0;
								endcase
							3'd2:
								(* full_case, parallel_case *)
								case (inst_config_state[i + 1][22-:3])
									3'd4: inst_config_state[i + 1][52] = 1;
									3'd5: inst_config_state[i + 1][52] = 1;
									3'd6: inst_config_state[i + 1][52] = 1;
									3'd7: inst_config_state[i + 1][52] = 1;
									default: inst_config_state[i + 1][52] = 0;
								endcase
							default: inst_config_state[i + 1][52] = 1;
						endcase
						if (setvl_reserved_bits[i])
							inst_config_state[i + 1][52] = 1'b1;
						if (is_msettn[i])
							inst_config_state[i + 1][52] = inst_config_state[i][52];
						else begin
							if (inst_config_state[i + 1][19] && (inst_config_state[i + 1][28-:3] >= 3'd2))
								inst_config_state[i + 1][52] = 1'b1;
							if (inst_config_state[i + 1][18-:2] != 2'b00) begin
								if ((((inst_config_state[i + 1][28-:3] == 3'd1) && (inst_config_state[i + 1][18-:2] == 2'd3)) || ((inst_config_state[i + 1][28-:3] == 3'd2) && (inst_config_state[i + 1][18-:2] >= 2'd2))) || (inst_config_state[i + 1][28-:3] > 3'd2))
									inst_config_state[i + 1][52] = 1'b1;
							end
						end
						(* full_case, parallel_case *)
						case (inst_config_state[i + 1][22-:3])
							3'd5: vlmax[i] = 2 >> inst_config_state[i + 1][28-:3];
							3'd6: vlmax[i] = 4 >> inst_config_state[i + 1][28-:3];
							3'd7: vlmax[i] = 8 >> inst_config_state[i + 1][28-:3];
							3'd0: vlmax[i] = 16 >> inst_config_state[i + 1][28-:3];
							3'd1: vlmax[i] = 32 >> inst_config_state[i + 1][28-:3];
							3'd2: vlmax[i] = 64 >> inst_config_state[i + 1][28-:3];
							3'd3: vlmax[i] = 128 >> inst_config_state[i + 1][28-:3];
							default: vlmax[i] = 0;
						endcase
						if (inst_config_state[i + 1][52]) begin
							inst_config_state[i + 1][51-:8] = 0;
							inst_config_state[i + 1][28-:3] = 3'd0;
							inst_config_state[i + 1][25-:3] = 3'd0;
							inst_config_state[i + 1][22-:3] = 3'd0;
							inst_config_state[i + 1][35] = 0;
							inst_config_state[i + 1][36] = 0;
							inst_config_state[i + 1][18-:2] = 2'b00;
							inst_config_state[i + 1][2-:3] = 3'b000;
							inst_config_state[i + 1][16-:14] = 14'd0;
							inst_config_state[i + 1][19] = 1'b0;
						end
						else if (avl[i] > vlmax[i]) begin
							inst_config_state[i + 1][51-:8] = vlmax[i][7:0];
							inst_config_state[i + 1][25-:3] = inst_config_state[i + 1][22-:3];
						end
						else begin
							inst_config_state[i + 1][51-:8] = avl[i][7:0];
							inst_config_state[i + 1][25-:3] = inst_config_state[i + 1][22-:3];
						end
						if ((REDUCE_LMUL && !inst_config_state[i + 1][52]) && (inst_config_state[i + 1][18-:2] == 2'b00))
							inst_config_state[i + 1][25-:3] = compute_reduced_lmul(inst_config_state[i + 1][28-:3], inst_config_state[i + 1][51-:8], inst_config_state[i + 1][25-:3]);
					end
				end
		end
	end
	reg [N - 1:0] unaligned_cmd_valid;
	reg [(N * 148) - 1:0] unaligned_cmd_data;
	reg [N - 1:0] unaligned_trap_valid;
	reg [(N * 63) - 1:0] unaligned_trap_data;
	reg [N - 1:0] is_whole_reg;
	reg [52:0] next_config_state;
	always @(posedge clk_i or negedge rstn_i)
		if (!rstn_i) begin
			config_state_q[52] <= 1;
			config_state_q[51-:8] <= 0;
			config_state_q[43-:7] <= 0;
			config_state_q[36] <= 0;
			config_state_q[35] <= 0;
			config_state_q[34-:2] <= 2'd0;
			config_state_q[32] <= 0;
			config_state_q[31-:3] <= 3'b000;
			config_state_q[28-:3] <= 3'd0;
			config_state_q[25-:3] <= 3'd0;
			config_state_q[22-:3] <= 3'd0;
			config_state_q[19] <= 1'b0;
			config_state_q[18-:2] <= 2'b00;
			config_state_q[2-:3] <= 3'b000;
			config_state_q[16-:14] <= 14'd0;
		end
		else begin
			config_state_q <= next_config_state;
			if (lsu_vl_update_valid_i && !flush_i) begin
				config_state_q[51-:8] <= lsu_vl_update_data_i;
				config_state_q[25-:3] <= config_state_q[22-:3];
				if ((REDUCE_LMUL && !config_state_q[52]) && (config_state_q[18-:2] == 2'b00))
					config_state_q[25-:3] <= compute_reduced_lmul(config_state_q[28-:3], lsu_vl_update_data_i, config_state_q[22-:3]);
			end
			if (flush_i || vstart_valid_i)
				config_state_q[43-:7] <= vstart_i;
		end
	function automatic [1:0] rvv_emul_shift;
		input reg signed [4:0] emul_log2;  // 输入 emul log
		rvv_emul_shift = (emul_log2 <= 5'sd0 ? 2'd0 : (emul_log2 >= 5'sd3 ? 2'd3 : emul_log2[1:0]));
	endfunction
	function automatic [2:0] rvv_align_mask;
		input reg [1:0] shift;  // 输入 shift
		rvv_align_mask = (4'd1 << shift) - 4'd1;
	endfunction
	function automatic rvv_reg_aligned;
		input reg [4:0] reg_idx;  // 输入 reg 索引
		input reg [1:0] shift;  // 输入 shift
		rvv_reg_aligned = (reg_idx[2:0] & rvv_align_mask(shift)) == 3'd0;
	endfunction
	function automatic rvv_same_group;
		input reg [4:0] reg_a;  // 输入 reg a
		input reg [4:0] reg_b;  // 输入 reg b
		input reg [1:0] shift;  // 输入 shift
		rvv_same_group = ((reg_a ^ reg_b) & ~{2'b00, rvv_align_mask(shift)}) == 5'd0;
	endfunction
	function automatic rvv_no_group_overlap;
		input reg [4:0] reg_a;  // 输入 reg a
		input reg [1:0] shift_a;  // 输入 shift a
		input reg [4:0] reg_b;  // 输入 reg b
		input reg [1:0] shift_b;  // 输入 shift b
		rvv_no_group_overlap = !rvv_same_group(reg_a, reg_b, (shift_a > shift_b ? shift_a : shift_b));
	endfunction
	function automatic rvv_narrow_overlap_ok;
		input reg [4:0] vd;  // 输入 vd
		input reg [4:0] src;  // 输入 源
		input reg [1:0] shift_src;  // 输入 shift 源
		rvv_narrow_overlap_ok = !rvv_same_group(vd, src, shift_src) || rvv_reg_aligned(vd, shift_src);
	endfunction
	function automatic rvv_widen_2to1_overlap_ok;
		input reg [4:0] vd;  // 输入 vd
		input reg [1:0] shift_vd;  // 输入 shift vd
		input reg [4:0] src;  // 输入 源
		input reg signed [4:0] emul_src_log2;  // 输入 emul 源 log
		rvv_widen_2to1_overlap_ok = !rvv_same_group(vd, src, shift_vd) || ((emul_src_log2 >= 5'sd0) && ((src[2:0] & rvv_align_mask(shift_vd)) == (3'd1 << (shift_vd - 2'd1))));
	endfunction
	function automatic rvv_widen_4to1_overlap_ok;
		input reg [4:0] vd;  // 输入 vd
		input reg [1:0] shift_vd;  // 输入 shift vd
		input reg [4:0] src;  // 输入 源
		rvv_widen_4to1_overlap_ok = (!rvv_same_group(vd, src, shift_vd) || ((shift_vd == 2'd2) && (src[1:0] == 2'd3))) || ((shift_vd == 2'd3) && (src[2:0] == 3'd6));
	endfunction
	function automatic rvv_emul_valid;
		input reg signed [4:0] emul_log2;  // 输入 emul log
		rvv_emul_valid = (emul_log2 >= -5'sd2) && (emul_log2 <= 5'sd3);
	endfunction
	localparam OPFVF = 3'b101;
	localparam OPFVV = 3'b001;
	localparam OPIVI = 3'b011;
	localparam OPIVV = 3'b000;
	localparam OPIVX = 3'b100;
	localparam OPMVV = 3'b010;
	localparam OPMVX = 3'b110;
	function automatic rvv_alu_is_legal_dynamic;
		input reg [24:0] bits;  // 输入 位域
		input reg [52:0] arch_state;  // 输入 arch state
		input reg [6:0] vstart;  // 输入 vstart
											reg eew_mt_16;
											reg eew_mt_32;

		reg [4:0] vd;
		reg [4:0] vs1;
		reg [4:0] vs2;
		reg [2:0] funct3;
		reg [5:0] funct6;
		reg vm;
		reg signed [4:0] lmul_log2;
		reg signed [4:0] emul2_log2;
		reg signed [4:0] emul_half_log2;
		reg signed [4:0] emul_quart_log2;
		reg signed [4:0] eew16_log2;
		reg [1:0] shift1;
		reg [1:0] shift2;
		reg [1:0] shift_half;
		reg [1:0] shift_quart;
		reg [1:0] shift_eew16;
		reg vd_align1;
		reg vs2_align1;
		reg vs1_align1;
		reg vd_align2;
		reg vs2_align2;
		reg vs1_align2;
		reg widen_supported;
		reg require_zero_vstart;
		reg is_vtxmm_op;
		reg [0:1] _sv2v_jump;
		begin
			_sv2v_jump = 2'b00;
			vd = bits[4:0];
			funct3 = bits[7:5];
			vs1 = bits[12:8];
			vs2 = bits[17:13];
			vm = bits[18];
			funct6 = bits[24:19];
			case (arch_state[22-:3])
				3'd6: lmul_log2 = -5'sd2;
				3'd7: lmul_log2 = -5'sd1;
				3'd0: lmul_log2 = 5'sd0;
				3'd1: lmul_log2 = 5'sd1;
				3'd2: lmul_log2 = 5'sd2;
				3'd3: lmul_log2 = 5'sd3;
				default: begin
					rvv_alu_is_legal_dynamic = 1'b0;
					_sv2v_jump = 2'b11;
				end
			endcase
			if (_sv2v_jump == 2'b00) begin
				emul2_log2 = lmul_log2 + 5'sd1;
				emul_half_log2 = lmul_log2 - 5'sd1;
				emul_quart_log2 = lmul_log2 - 5'sd2;
				eew16_log2 = (lmul_log2 + 5'sd1) - $signed({3'b000, arch_state[27:26]});
				shift1 = rvv_emul_shift(lmul_log2);
				shift2 = rvv_emul_shift(emul2_log2);
				shift_half = rvv_emul_shift(emul_half_log2);
				shift_quart = rvv_emul_shift(emul_quart_log2);
				shift_eew16 = rvv_emul_shift(eew16_log2);
				vd_align1 = rvv_reg_aligned(vd, shift1);
				vs2_align1 = rvv_reg_aligned(vs2, shift1);
				vs1_align1 = rvv_reg_aligned(vs1, shift1);
				vd_align2 = rvv_reg_aligned(vd, shift2);
				vs2_align2 = rvv_reg_aligned(vs2, shift2);
				vs1_align2 = rvv_reg_aligned(vs1, shift2);
				widen_supported = ((arch_state[28-:3] == 3'd0) || (arch_state[28-:3] == 3'd1)) && rvv_emul_valid(emul2_log2);
				is_vtxmm_op = (funct6 == 6'b111100) && ((funct3 == 3'b000) || (funct3 == 3'b001));
				require_zero_vstart = ((is_vtxmm_op || ((funct3 == OPIVV) && (funct6[5:1] == 5'b11000))) || ((funct3 == OPMVV) && ((((funct6[5:3] == 3'b000) || ((funct6 == 6'b010000) && (vs1[4:1] == 4'b1000))) || ((funct6 == 6'b010100) && ((((vs1 == 5'b00001) || (vs1 == 5'b00010)) || (vs1 == 5'b00011)) || (vs1 == 5'b10000)))) || (funct6 == 6'b010111)))) || (((funct3 == OPFVV) && (funct6[5:3] == 3'b000)) && funct6[0]);
				if (require_zero_vstart && (vstart != {7 {1'sb0}})) begin
					rvv_alu_is_legal_dynamic = 1'b0;
					_sv2v_jump = 2'b11;
				end
				if (_sv2v_jump == 2'b00)
					case (funct3)
						OPIVV: begin
							if (is_vtxmm_op) begin
								if (((((arch_state[28-:3] == 3'd1) && (arch_state[22-:3] == 3'd1)) && (arch_state[18-:2] == 2'd2)) && !vs1[0]) && !vs2[0]) begin
									rvv_alu_is_legal_dynamic = 1'b1;
									_sv2v_jump = 2'b11;
								end
								if (_sv2v_jump == 2'b00) begin
									if (vs1[1] || vs2[1]) begin
										rvv_alu_is_legal_dynamic = 1'b0;
										_sv2v_jump = 2'b11;
									end
									if (_sv2v_jump == 2'b00) begin
										rvv_alu_is_legal_dynamic = ((arch_state[28-:3] == 3'd0) && (arch_state[22-:3] == 3'd0)) && (arch_state[18-:2] == 2'd3);
										_sv2v_jump = 2'b11;
									end
								end
							end
							if (_sv2v_jump == 2'b00)
								case (funct6)
									6'b001100: begin
										rvv_alu_is_legal_dynamic = (((vd_align1 && vs2_align1) && vs1_align1) && rvv_no_group_overlap(vd, shift1, vs2, shift1)) && rvv_no_group_overlap(vd, shift1, vs1, shift1);
										_sv2v_jump = 2'b11;
									end
									6'b001110: begin
										rvv_alu_is_legal_dynamic = (((((rvv_emul_valid(eew16_log2) && vd_align1) && vs2_align1) && rvv_reg_aligned(vs1, shift_eew16)) && rvv_no_group_overlap(vd, shift1, vs2, shift1)) && rvv_no_group_overlap(vd, shift1, vs1, shift_eew16)) && ((arch_state[28-:3] == 3'd1) || rvv_no_group_overlap(vs2, shift1, vs1, shift_eew16));
										_sv2v_jump = 2'b11;
									end
									6'b010000, 6'b010010: begin
										rvv_alu_is_legal_dynamic = ((((vd_align1 && vs2_align1) && vs1_align1) && (vd != 5'd0)) && (vs2 != 5'd0)) && (vs1 != 5'd0);
										_sv2v_jump = 2'b11;
									end
									6'b010001, 6'b010011, 6'b011000, 6'b011001, 6'b011010, 6'b011011, 6'b011100, 6'b011101: begin
										rvv_alu_is_legal_dynamic = ((vs2_align1 && vs1_align1) && rvv_narrow_overlap_ok(vd, vs2, shift1)) && rvv_narrow_overlap_ok(vd, vs1, shift1);
										_sv2v_jump = 2'b11;
									end
									6'b010111: begin
										rvv_alu_is_legal_dynamic = vd_align1 && (vm ? vs1_align1 : (vs2_align1 && vs1_align1) && (vd != 5'd0));
										_sv2v_jump = 2'b11;
									end
									6'b101100, 6'b101101, 6'b101110, 6'b101111: begin
										rvv_alu_is_legal_dynamic = ((((widen_supported && vd_align1) && vs2_align2) && vs1_align1) && rvv_narrow_overlap_ok(vd, vs2, shift2)) && rvv_no_group_overlap(vs2, shift2, vs1, shift1);
										_sv2v_jump = 2'b11;
									end
									6'b110000, 6'b110001: begin
										rvv_alu_is_legal_dynamic = (((arch_state[28-:3] == 3'd0) || (arch_state[28-:3] == 3'd1)) && vs2_align1) && rvv_no_group_overlap(vs2, shift1, vs1, 2'd0);
										_sv2v_jump = 2'b11;
									end
									default: begin
										rvv_alu_is_legal_dynamic = (vd_align1 && vs2_align1) && vs1_align1;
										_sv2v_jump = 2'b11;
									end
								endcase
						end
						OPIVX, OPIVI:
							case (funct6)
								6'b001100, 6'b001110: begin
									rvv_alu_is_legal_dynamic = (vd_align1 && vs2_align1) && rvv_no_group_overlap(vd, shift1, vs2, shift1);
									_sv2v_jump = 2'b11;
								end
								6'b001111: begin
									rvv_alu_is_legal_dynamic = vd_align1 && vs2_align1;
									_sv2v_jump = 2'b11;
								end
								6'b010000, 6'b010010: begin
									rvv_alu_is_legal_dynamic = ((vd_align1 && vs2_align1) && (vd != 5'd0)) && (vs2 != 5'd0);
									_sv2v_jump = 2'b11;
								end
								6'b010001, 6'b010011, 6'b011000, 6'b011001, 6'b011010, 6'b011011, 6'b011100, 6'b011101, 6'b011110, 6'b011111: begin
									rvv_alu_is_legal_dynamic = vs2_align1 && rvv_narrow_overlap_ok(vd, vs2, shift1);
									_sv2v_jump = 2'b11;
								end
								6'b010111: begin
									rvv_alu_is_legal_dynamic = vd_align1 && (vm || (vs2_align1 && (vd != 5'd0)));
									_sv2v_jump = 2'b11;
								end
								6'b101100, 6'b101101, 6'b101110, 6'b101111: begin
									rvv_alu_is_legal_dynamic = ((widen_supported && vd_align1) && vs2_align2) && rvv_narrow_overlap_ok(vd, vs2, shift2);
									_sv2v_jump = 2'b11;
								end
								default: begin
									rvv_alu_is_legal_dynamic = vd_align1 && vs2_align1;
									_sv2v_jump = 2'b11;
								end
							endcase
						OPMVV:
							case (funct6)
								6'b000000, 6'b000001, 6'b000010, 6'b000011, 6'b000100, 6'b000101, 6'b000110, 6'b000111: begin
									rvv_alu_is_legal_dynamic = vs2_align1;
									_sv2v_jump = 2'b11;
								end
								6'b010000: begin
									rvv_alu_is_legal_dynamic = 1'b1;
									_sv2v_jump = 2'b11;
								end
								6'b010010:
									if (vs1[1]) begin
										rvv_alu_is_legal_dynamic = (((((arch_state[28-:3] == 3'd1) || (arch_state[28-:3] == 3'd2)) && rvv_emul_valid(emul_half_log2)) && vd_align1) && rvv_reg_aligned(vs2, shift_half)) && rvv_widen_2to1_overlap_ok(vd, shift1, vs2, emul_half_log2);
										_sv2v_jump = 2'b11;
									end
									else begin
										rvv_alu_is_legal_dynamic = ((((arch_state[28-:3] == 3'd2) && rvv_emul_valid(emul_quart_log2)) && vd_align1) && rvv_reg_aligned(vs2, shift_quart)) && rvv_widen_4to1_overlap_ok(vd, shift1, vs2);
										_sv2v_jump = 2'b11;
									end
								6'b010100:
									case (vs1)
										5'b00001, 5'b00010, 5'b00011: begin
											rvv_alu_is_legal_dynamic = (vd != vs2) && (vm || (vd != 5'd0));
											_sv2v_jump = 2'b11;
										end
										5'b10000: begin
											rvv_alu_is_legal_dynamic = (vd_align1 && rvv_no_group_overlap(vd, shift1, vs2, 2'd0)) && (vm || (vd != 5'd0));
											_sv2v_jump = 2'b11;
										end
										5'b10001: begin
											rvv_alu_is_legal_dynamic = (vd_align1 && (vs2 == 5'd0)) && (vm || (vd != 5'd0));
											_sv2v_jump = 2'b11;
										end
										default: begin
											rvv_alu_is_legal_dynamic = 1'b0;
											_sv2v_jump = 2'b11;
										end
									endcase
								6'b010111: begin
									rvv_alu_is_legal_dynamic = ((((vm && vd_align1) && vs2_align1) && rvv_no_group_overlap(vd, shift1, vs2, shift1)) && rvv_no_group_overlap(vd, shift1, vs1, 2'd0)) && rvv_no_group_overlap(vs2, shift1, vs1, 2'd0);
									_sv2v_jump = 2'b11;
								end
								6'b011000, 6'b011001, 6'b011010, 6'b011011, 6'b011100, 6'b011101, 6'b011110, 6'b011111: begin
									rvv_alu_is_legal_dynamic = vm;
									_sv2v_jump = 2'b11;
								end
								6'b110000, 6'b110001, 6'b110010, 6'b110011, 6'b111000, 6'b111010, 6'b111011: begin
									rvv_alu_is_legal_dynamic = ((((widen_supported && vd_align2) && vs2_align1) && vs1_align1) && rvv_widen_2to1_overlap_ok(vd, shift2, vs2, lmul_log2)) && rvv_widen_2to1_overlap_ok(vd, shift2, vs1, lmul_log2);
									_sv2v_jump = 2'b11;
								end
								6'b110100, 6'b110101, 6'b110110, 6'b110111: begin
									rvv_alu_is_legal_dynamic = ((((widen_supported && vd_align2) && vs2_align2) && vs1_align1) && rvv_widen_2to1_overlap_ok(vd, shift2, vs1, lmul_log2)) && rvv_no_group_overlap(vs2, shift2, vs1, shift1);
									_sv2v_jump = 2'b11;
								end
								6'b111100, 6'b111101, 6'b111111: begin
									rvv_alu_is_legal_dynamic = ((((widen_supported && vd_align2) && vs2_align1) && vs1_align1) && rvv_no_group_overlap(vd, shift2, vs2, shift1)) && rvv_no_group_overlap(vd, shift2, vs1, shift1);
									_sv2v_jump = 2'b11;
								end
								default: begin
									rvv_alu_is_legal_dynamic = (vd_align1 && vs2_align1) && vs1_align1;
									_sv2v_jump = 2'b11;
								end
							endcase
						OPMVX:
							case (funct6)
								6'b001110: begin
									rvv_alu_is_legal_dynamic = (vd_align1 && vs2_align1) && rvv_no_group_overlap(vd, shift1, vs2, shift1);
									_sv2v_jump = 2'b11;
								end
								6'b010000:
									case (vs2)
										5'b00000: begin
											rvv_alu_is_legal_dynamic = vm;
											_sv2v_jump = 2'b11;
										end
										5'b11100: begin
											rvv_alu_is_legal_dynamic = (vm && (vs1 == 5'd0)) && (vd == 5'd0);
											_sv2v_jump = 2'b11;
										end
										5'b11110: begin											eew_mt_16 = ((arch_state[28-:3] == 3'd0) && (arch_state[18-:2] == 2'd2)) || ((arch_state[28-:3] == 3'd1) && (arch_state[18-:2] == 2'd1));
											eew_mt_32 = (((arch_state[28-:3] == 3'd0) && (arch_state[18-:2] == 2'd3)) || ((arch_state[28-:3] == 3'd1) && (arch_state[18-:2] == 2'd2))) || ((arch_state[28-:3] == 3'd2) && (arch_state[18-:2] == 2'd1));
											rvv_alu_is_legal_dynamic = ((((vm && (vs1 == 5'd0)) && (vd[0] == 1'b0)) && (arch_state[18-:2] != 2'b00)) && (!eew_mt_16 || (vd[1] == 1'b0))) && (!eew_mt_32 || (vd[2:1] == 2'b00));
											_sv2v_jump = 2'b11;
										end
										5'b11111: begin
											rvv_alu_is_legal_dynamic = (vm && (arch_state[18-:2] != 2'b00)) && ((((arch_state[28-:3] == 3'd0) && (((arch_state[22-:3] == 3'd6) || (arch_state[22-:3] == 3'd7)) || (arch_state[22-:3] == 3'd0))) || (((arch_state[28-:3] == 3'd1) && (arch_state[22-:3] == 3'd1)) && (vd[0] == 1'b0))) || (((arch_state[28-:3] == 3'd2) && (arch_state[22-:3] == 3'd2)) && (vd[1:0] == 2'b00)));
											_sv2v_jump = 2'b11;
										end
										default: begin
											rvv_alu_is_legal_dynamic = 1'b0;
											_sv2v_jump = 2'b11;
										end
									endcase
								6'b010111: begin
									rvv_alu_is_legal_dynamic = ((vm && (vd == 5'd0)) && (arch_state[18-:2] != 2'b00)) && ((((arch_state[28-:3] == 3'd0) && (((arch_state[22-:3] == 3'd6) || (arch_state[22-:3] == 3'd7)) || (arch_state[22-:3] == 3'd0))) || (((arch_state[28-:3] == 3'd1) && (arch_state[22-:3] == 3'd1)) && (vs2[0] == 1'b0))) || (((arch_state[28-:3] == 3'd2) && (arch_state[22-:3] == 3'd2)) && (vs2[1:0] == 2'b00)));
									_sv2v_jump = 2'b11;
								end
								6'b110000, 6'b110001, 6'b110010, 6'b110011, 6'b111000, 6'b111010, 6'b111011: begin
									rvv_alu_is_legal_dynamic = ((widen_supported && vd_align2) && vs2_align1) && rvv_widen_2to1_overlap_ok(vd, shift2, vs2, lmul_log2);
									_sv2v_jump = 2'b11;
								end
								6'b110100, 6'b110101, 6'b110110, 6'b110111: begin
									rvv_alu_is_legal_dynamic = (widen_supported && vd_align2) && vs2_align2;
									_sv2v_jump = 2'b11;
								end
								6'b111100, 6'b111101, 6'b111110, 6'b111111: begin
									rvv_alu_is_legal_dynamic = ((widen_supported && vd_align2) && vs2_align1) && rvv_no_group_overlap(vd, shift2, vs2, shift1);
									_sv2v_jump = 2'b11;
								end
								default: begin
									rvv_alu_is_legal_dynamic = vd_align1 && vs2_align1;
									_sv2v_jump = 2'b11;
								end
							endcase
						OPFVV: begin
							if (arch_state[31-:3] >= 3'd5) begin
								rvv_alu_is_legal_dynamic = 1'b0;
								_sv2v_jump = 2'b11;
							end
							if (_sv2v_jump == 2'b00) begin
								if (is_vtxmm_op) begin
									rvv_alu_is_legal_dynamic = ((((((arch_state[28-:3] == 3'd2) && (arch_state[22-:3] == 3'd2)) && (arch_state[18-:2] == 2'd1)) && !arch_state[19]) && (vs1[1:0] == 2'b00)) && (vs2[1:0] == 2'b00)) || ((((((((arch_state[28-:3] == 3'd1) && (arch_state[22-:3] == 3'd1)) && (arch_state[18-:2] == 2'd2)) && arch_state[19]) && (vs1[2] == 1'b0)) && (vs1[0] == 1'b0)) && (vs2[2] == 1'b0)) && (vs2[0] == 1'b0));
									_sv2v_jump = 2'b11;
								end
								if (_sv2v_jump == 2'b00)
									case (funct6)
										6'b000001, 6'b000011, 6'b000101, 6'b000111: begin
											rvv_alu_is_legal_dynamic = (arch_state[28-:3] == 3'd2) && vs2_align1;
											_sv2v_jump = 2'b11;
										end
										6'b010000: begin
											rvv_alu_is_legal_dynamic = arch_state[28-:3] == 3'd2;
											_sv2v_jump = 2'b11;
										end
										6'b010011: begin
											rvv_alu_is_legal_dynamic = ((arch_state[28-:3] == 3'd2) && vd_align1) && vs2_align1;
											_sv2v_jump = 2'b11;
										end
										6'b010010:
											case (vs1)
												5'b01010, 5'b01011, 5'b01101: begin
													rvv_alu_is_legal_dynamic = ((((arch_state[28-:3] == 3'd1) && rvv_emul_valid(emul2_log2)) && vd_align2) && vs2_align1) && rvv_widen_2to1_overlap_ok(vd, shift2, vs2, lmul_log2);
													_sv2v_jump = 2'b11;
												end
												5'b10000, 5'b10001, 5'b10110, 5'b10111, 5'b11101: begin
													rvv_alu_is_legal_dynamic = ((((arch_state[28-:3] == 3'd1) && rvv_emul_valid(emul2_log2)) && vd_align1) && vs2_align2) && rvv_narrow_overlap_ok(vd, vs2, shift2);
													_sv2v_jump = 2'b11;
												end
												default: begin
													rvv_alu_is_legal_dynamic = ((arch_state[28-:3] == 3'd2) && vd_align1) && vs2_align1;
													_sv2v_jump = 2'b11;
												end
											endcase
										6'b011000, 6'b011001, 6'b011011, 6'b011100: begin
											rvv_alu_is_legal_dynamic = ((((arch_state[28-:3] == 3'd2) && vs2_align1) && vs1_align1) && rvv_narrow_overlap_ok(vd, vs2, shift1)) && rvv_narrow_overlap_ok(vd, vs1, shift1);
											_sv2v_jump = 2'b11;
										end
										6'b111011: begin
											rvv_alu_is_legal_dynamic = ((((((arch_state[28-:3] == 3'd1) && rvv_emul_valid(emul2_log2)) && vd_align2) && vs2_align1) && vs1_align1) && rvv_no_group_overlap(vd, shift2, vs2, shift1)) && rvv_no_group_overlap(vd, shift2, vs1, shift1);
											_sv2v_jump = 2'b11;
										end
										default: begin
											rvv_alu_is_legal_dynamic = (((arch_state[28-:3] == 3'd2) && vd_align1) && vs2_align1) && vs1_align1;
											_sv2v_jump = 2'b11;
										end
									endcase
							end
						end
						OPFVF: begin
							if (arch_state[31-:3] >= 3'd5) begin
								rvv_alu_is_legal_dynamic = 1'b0;
								_sv2v_jump = 2'b11;
							end
							if (_sv2v_jump == 2'b00)
								case (funct6)
									6'b001110: begin
										rvv_alu_is_legal_dynamic = (((arch_state[28-:3] == 3'd2) && vd_align1) && vs2_align1) && rvv_no_group_overlap(vd, shift1, vs2, shift1);
										_sv2v_jump = 2'b11;
									end
									6'b010000: begin
										rvv_alu_is_legal_dynamic = arch_state[28-:3] == 3'd2;
										_sv2v_jump = 2'b11;
									end
									6'b010111: begin
										rvv_alu_is_legal_dynamic = ((arch_state[28-:3] == 3'd2) && vd_align1) && (vm || (vs2_align1 && (vd != 5'd0)));
										_sv2v_jump = 2'b11;
									end
									6'b011000, 6'b011001, 6'b011011, 6'b011100, 6'b011101, 6'b011111: begin
										rvv_alu_is_legal_dynamic = ((arch_state[28-:3] == 3'd2) && vs2_align1) && rvv_narrow_overlap_ok(vd, vs2, shift1);
										_sv2v_jump = 2'b11;
									end
									6'b111011: begin
										rvv_alu_is_legal_dynamic = ((((arch_state[28-:3] == 3'd1) && rvv_emul_valid(emul2_log2)) && vd_align2) && vs2_align1) && rvv_no_group_overlap(vd, shift2, vs2, shift1);
										_sv2v_jump = 2'b11;
									end
									default: begin
										rvv_alu_is_legal_dynamic = ((arch_state[28-:3] == 3'd2) && vd_align1) && vs2_align1;
										_sv2v_jump = 2'b11;
									end
								endcase
						end
						default: begin
							rvv_alu_is_legal_dynamic = 1'b1;
							_sv2v_jump = 2'b11;
						end
					endcase
			end
		end
	endfunction
	localparam VSMUL_VMVNRR = 6'b100111;
	always @(*) begin : sv2v_autoblock_11
		reg seen_trap;
		if (_sv2v_0)
			;
		seen_trap = 1'b0;
		next_config_state = inst_config_state[0];
		begin : sv2v_autoblock_12
			reg signed [31:0] i;
			for (i = 0; i < N; i = i + 1)
				begin
					is_whole_reg[i] = ((((inst_q[i][26-:2] == 2'd2) && (inst_q[i][7:5] == OPIVI)) && (inst_q[i][24:19] == VSMUL_VMVNRR)) && (inst_q[i][18] == 1'b1)) && (inst_q[i][12:11] == 2'b00);
					unaligned_trap_valid[i] = valid_inst_q[i] && ((((((inst_q[i][26-:2] == 2'd2) && !vconfig_change[i]) && !is_whole_reg[i]) && (inst_config_state[i + 1][52] || !rvv_alu_is_legal_dynamic(inst_q[i][24-:25], inst_config_state[i + 1], inst_config_state[i][43-:7]))) || mset_illegal_trap[i]) || ((((inst_q[i][26-:2] == 2'd2) && !vconfig_change[i]) && (inst_config_state[i + 1][18-:2] == 2'b00)) && ((((((inst_q[i][7:5] == 3'b110) && (inst_q[i][24:19] == 6'b010000)) && (inst_q[i][17:13] == 5'b11111)) || ((inst_q[i][7:5] == 3'b110) && (inst_q[i][24:19] == 6'b010111))) || (((inst_q[i][7:5] == 3'b110) && (inst_q[i][24:19] == 6'b010000)) && (inst_q[i][17:13] == 5'b11110))) || ((inst_q[i][24:18] == 7'b1111001) && ((inst_q[i][7:5] == 3'b000) || (inst_q[i][7:5] == 3'b001))))));
					seen_trap = seen_trap || unaligned_trap_valid[i];
					if (!seen_trap)
						next_config_state = inst_config_state[i + 1];
					unaligned_trap_data[i * 63+:63] = inst_q[i];
					unaligned_cmd_valid[i] = ((valid_inst_q[i] && !vconfig_change[i]) && !mset_writes_rd[i]) && !seen_trap;
					unaligned_cmd_data[(i * 148) + 115-:4] = inst_q[i][62-:4];
					unaligned_cmd_data[(i * 148) + 147-:32] = inst_q[i][58-:32];
					unaligned_cmd_data[(i * 148) + 111-:2] = inst_q[i][26-:2];
					unaligned_cmd_data[(i * 148) + 109-:25] = inst_q[i][24-:25];
					unaligned_cmd_data[(i * 148) + 52-:53] = inst_config_state[i + 1];
					unaligned_cmd_data[(i * 148) + 43-:7] = inst_config_state[i][43-:7];
					unaligned_cmd_data[(i * 148) + 84-:32] = (inst_q[i][7] ? (inst_q[i][7:5] == 3'b101 ? freg_read_data_i[i * 32+:32] : ((inst_q[i][26-:2] != 2'd2) && (inst_q[i][21:19] == 3'b100) ? reg_read_data_i[((2 * i) + 1) * 32+:32] : reg_read_data_i[(2 * i) * 32+:32])) : 0);
					reg_write_valid_o[i] = ((vconfig_change[i] && !is_msettype[i]) || mset_writes_rd[i]) && !seen_trap;
					reg_write_addr_o[i * 5+:5] = inst_q[i][4:0];
					reg_write_data_o[i * 32+:32] = (mset_writes_rd[i] ? mset_rd_data[i] : {{24 {1'b0}}, inst_config_state[i + 1][51-:8]});
					vme_mtype_valid_o[i] = ((vconfig_change[i] && !is_msettn[i]) || mset_writes_rd[i]) && !seen_trap;
					vme_mtype_data_o[i * 32+:32] = {8'd0, inst_config_state[i + 1][16-:14], 2'd0, inst_config_state[i + 1][2-:3], 3'd0, inst_config_state[i + 1][18-:2]};
					vme_mtype_tag_o[i * 4+:4] = inst_q[i][62-:4];
				end
		end
	end
	Aligner_A2951 #(.N(N)) cmd_aligner(
		.valid_in_i(unaligned_cmd_valid),
		.data_in_i(unaligned_cmd_data),
		.valid_out_o(cmd_valid_o),
		.data_out_o(cmd_data_o)
	);
	// 同拍多条指令异常时，最低编号的指令最早。高编号先赋值，低编号覆盖。
    // 默认异常码为 2。每个组合出口都有默认值，无需为循环退出保留状态。
    reg [62:0] trap_data;
    integer lane_index;
    assign trap_valid_o = |unaligned_trap_valid;
    assign trap_data_o = trap_data;
    always @* begin
      trap_data = {4'b0, 32'b0, 2'd2, 25'b0};
      for (lane_index = N-1; lane_index >= 0; lane_index = lane_index-1)
        if (unaligned_trap_valid[lane_index])
          trap_data = unaligned_trap_data[lane_index*63 +: 63];
    end
    initial _sv2v_0 = 0;
endmodule
