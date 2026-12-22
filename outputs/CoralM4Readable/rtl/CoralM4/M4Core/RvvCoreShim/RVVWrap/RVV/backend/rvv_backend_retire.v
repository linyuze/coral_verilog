// 把已经完成且允许提交的结果送到寄存器和标量侧。
// 原始实现  hdl/verilog/rvv/design/rvv_backend_retire.sv
// 直接子实例  rvv_backend_retire_waw ×1
// CoralNPU M4 | rvv_backend_retire | SV → Verilog
module rvv_backend_retire (
	rob2rt_write_valid,
	rob2rt_write_data,
	rt2rob_write_ready,
	rt2xrf_write_valid,
	rt2rvs_write_data,
	rvs2rt_write_ready,
	rt2frf_write_valid,
	frf2rt_write_ready,
	rt2vrf_write_valid,
	rt2vrf_write_data,
	rt2vcsr_write_valid,
	rt2vcsr_write_data,
	vcsr2rt_write_ready,
	rt2vxsat_write_valid,
	rt2vxsat_write_data,
	vxsat2rt_write_ready,
	zvtFpexpVld,
	zvtFpexp,
	zvtFpexpRdy,
	rt2fcsr_write_valid,
	rt2fcsr_write_data,
	fcsr2rt_write_ready,
	rvvrob2rt_valid,
	rvvrob2rt_data,
	vrf_data
);
	reg _sv2v_0;
	input wire [3:0] rob2rt_write_valid;
	input wire [1423:0] rob2rt_write_data;
	output reg [3:0] rt2rob_write_ready;
	output reg [3:0] rt2xrf_write_valid;
	output reg [291:0] rt2rvs_write_data;
	input wire [3:0] rvs2rt_write_ready;
	output reg [3:0] rt2frf_write_valid;
	input wire [3:0] frf2rt_write_ready;
	output reg [3:0] rt2vrf_write_valid;
	output reg [723:0] rt2vrf_write_data;
	output wire rt2vcsr_write_valid;
	output wire [52:0] rt2vcsr_write_data;
	input wire vcsr2rt_write_ready;
	output wire rt2vxsat_write_valid;
	output wire [0:0] rt2vxsat_write_data;
	input wire vxsat2rt_write_ready;
	input wire zvtFpexpVld;
	input wire [4:0] zvtFpexp;
	output wire zvtFpexpRdy;
	output wire rt2fcsr_write_valid;
	output wire [4:0] rt2fcsr_write_data;
	input wire fcsr2rt_write_ready;
	output reg [3:0] rvvrob2rt_valid;
	output reg [1423:0] rvvrob2rt_data;
	input wire [4095:0] vrf_data;
	wire [3:0] w_valid_chkTrap;
	wire [63:0] w_strobe;
	wire [19:0] w_addr;
	wire [3:0] w_valid;
	wire [511:0] w_data;
	wire [3:0] trap_flag;
	wire [211:0] w_vcsr;
	wire [63:0] w_vxsaturate;
	wire [3:0] w_vxsat;
	wire [63:0] fpexp_nv_lanes;
	wire [63:0] fpexp_dz_lanes;
	wire [63:0] fpexp_of_lanes;
	wire [63:0] fpexp_uf_lanes;
	wire [63:0] fpexp_nx_lanes;
	wire [3:0] fpexp_nv;
	wire [3:0] fpexp_dz;
	wire [3:0] fpexp_of;
	wire [3:0] fpexp_uf;
	wire [3:0] fpexp_nx;
	wire [19:0] w_fpexp;
	wire [3:0] w_fpexp_vld;
	wire [3:0] fcsr2rt_ready;
	wire [15:4] waw;
	reg [3:0] hit_waw;
	wire [3:0] vrfres_valid;
	wire [511:0] vrfres;
	wire [63:0] vrfres_strobe;
	wire [3:0] w_vrf_valid;
	wire [3:0] w_vrf;
	wire [3:0] w_xrf_valid;
	wire [3:0] w_xrf;
	wire [3:0] w_frf_valid;
	wire [3:0] w_frf;
	wire [3:0] vxsat2rt_ready;
	genvar _gv_i_51;
	genvar _gv_j_22;
	generate
		for (_gv_j_22 = 0; _gv_j_22 < 4; _gv_j_22 = _gv_j_22 + 1) begin : gen_inter_logic
			localparam j = _gv_j_22;
			assign w_addr[j * 5+:5] = rob2rt_write_data[(j * 356) + 316-:5];
			assign w_valid[j] = rob2rt_write_data[(j * 356) + 317];
			assign w_data[j * 128+:128] = rob2rt_write_data[(j * 356) + 311-:128];
			assign trap_flag[j] = rob2rt_write_data[(j * 356) + 149];
			assign w_vcsr[j * 53+:53] = rob2rt_write_data[(j * 356) + 148-:53];
			for (_gv_i_51 = 0; _gv_i_51 < 16; _gv_i_51 = _gv_i_51 + 1) begin : gen_vlenb
				localparam i = _gv_i_51;
				assign w_strobe[(j * 16) + i] = rob2rt_write_data[(j * 356) + (150 + (i * 2))+:2] == 2'b11;
				assign w_vxsaturate[(j * 16) + i] = w_strobe[(j * 16) + i] & rob2rt_write_data[(j * 356) + (80 + i)];
				assign fpexp_nv_lanes[(j * 16) + i] = w_strobe[(j * 16) + i] & rob2rt_write_data[(j * 356) + (0 + ((i * 5) + 4))];
				assign fpexp_dz_lanes[(j * 16) + i] = w_strobe[(j * 16) + i] & rob2rt_write_data[(j * 356) + (0 + ((i * 5) + 3))];
				assign fpexp_of_lanes[(j * 16) + i] = w_strobe[(j * 16) + i] & rob2rt_write_data[(j * 356) + (0 + ((i * 5) + 2))];
				assign fpexp_uf_lanes[(j * 16) + i] = w_strobe[(j * 16) + i] & rob2rt_write_data[(j * 356) + (0 + ((i * 5) + 1))];
				assign fpexp_nx_lanes[(j * 16) + i] = w_strobe[(j * 16) + i] & rob2rt_write_data[(j * 356) + (0 + (i * 5))];
			end
			assign w_vxsat[j+:1] = |w_vxsaturate[j * 16+:16];
			assign fpexp_nv[j] = |fpexp_nv_lanes[j * 16+:16];
			assign fpexp_dz[j] = |fpexp_dz_lanes[j * 16+:16];
			assign fpexp_of[j] = |fpexp_of_lanes[j * 16+:16];
			assign fpexp_uf[j] = |fpexp_uf_lanes[j * 16+:16];
			assign fpexp_nx[j] = |fpexp_nx_lanes[j * 16+:16];
			assign w_fpexp[(j * 5) + 4] = fpexp_nv[j];
			assign w_fpexp[(j * 5) + 3] = fpexp_dz[j];
			assign w_fpexp[(j * 5) + 2] = fpexp_of[j];
			assign w_fpexp[(j * 5) + 1] = fpexp_uf[j];
			assign w_fpexp[j * 5] = fpexp_nx[j];
			assign w_fpexp_vld[j] = |w_fpexp[j * 5+:5];
			if (j == 0) begin : gen_0
				assign w_valid_chkTrap[0] = !trap_flag[0] && rob2rt_write_valid[0];
			end
			else begin : gen_j
				assign w_valid_chkTrap[j] = !(|trap_flag[j - 1:0]) && rob2rt_write_valid[j];
			end
			assign w_vrf[j] = (rob2rt_write_data[(j * 356) + 183-:2] == 2'd1) && rob2rt_write_data[(j * 356) + 317];
			assign w_vrf_valid[j] = w_valid_chkTrap[j] && w_vrf[j];
			assign w_xrf[j] = (rob2rt_write_data[(j * 356) + 183-:2] == 2'd2) && rob2rt_write_data[(j * 356) + 317];
			assign w_xrf_valid[j] = w_valid_chkTrap[j] && w_xrf[j];
			assign w_frf[j] = (rob2rt_write_data[(j * 356) + 183-:2] == 2'd3) && rob2rt_write_data[(j * 356) + 317];
			assign w_frf_valid[j] = w_valid_chkTrap[j] && w_frf[j];
		end
	endgenerate
	assign vrfres[0+:128] = w_data[0+:128];
	assign vrfres_strobe[0+:16] = w_strobe[0+:16];
	generate
		for (_gv_j_22 = 1; _gv_j_22 < 4; _gv_j_22 = _gv_j_22 + 1) begin : process_waw
			localparam j = _gv_j_22;
			rvv_backend_retire_waw #(.UOP_NUM(j + 1)) u_process_waw(
				.valid(w_vrf_valid[j:0] & rt2rob_write_ready[j:0]),
				.w_index(w_addr[5 * ((j >= 0 ? j : (j + (j >= 0 ? j + 1 : 1 - j)) - 1) - ((j >= 0 ? j + 1 : 1 - j) - 1))+:5 * (j >= 0 ? j + 1 : 1 - j)]),
				.w_strobe(w_strobe[16 * ((j >= 0 ? j : (j + (j >= 0 ? j + 1 : 1 - j)) - 1) - ((j >= 0 ? j + 1 : 1 - j) - 1))+:16 * (j >= 0 ? j + 1 : 1 - j)]),
				.w_data(w_data[128 * ((j >= 0 ? j : (j + (j >= 0 ? j + 1 : 1 - j)) - 1) - ((j >= 0 ? j + 1 : 1 - j) - 1))+:128 * (j >= 0 ? j + 1 : 1 - j)]),
				.waw(waw[j * 4+:4]),
				.res(vrfres[j * 128+:128]),
				.res_strobe(vrfres_strobe[j * 16+:16])
			);
		end
	endgenerate
	always @(*) begin
		if (_sv2v_0)
			;
		hit_waw = 'b0;
		begin : sv2v_autoblock_1
			reg signed [31:0] i;
			for (i = 1; i < 4; i = i + 1)
				hit_waw = hit_waw | waw[i * 4+:4];
		end
	end
	assign vrfres_valid = (w_vrf_valid & rt2rob_write_ready) & ~hit_waw;
	assign rt2vcsr_write_valid = (rob2rt_write_valid[0] && trap_flag[0]) && vcsr2rt_write_ready;
	assign rt2vcsr_write_data = w_vcsr[0+:53];
	assign vxsat2rt_ready = ~(w_vrf_valid & w_vxsat) | {4 {vxsat2rt_write_ready}};
	assign rt2vxsat_write_valid = |((w_vrf_valid & rt2rob_write_ready) & w_vxsat) && !trap_flag[0];
	assign rt2vxsat_write_data = rt2vxsat_write_valid;
	assign fcsr2rt_ready = ~w_fpexp_vld | {4 {fcsr2rt_write_ready}};
	assign zvtFpexpRdy = ~zvtFpexpVld | fcsr2rt_write_ready;
	assign rt2fcsr_write_valid = (trap_flag[0] ? 'b0 : |((w_fpexp_vld & rob2rt_write_valid) & rt2rob_write_ready) || (zvtFpexpVld & fcsr2rt_write_ready));
	assign rt2fcsr_write_data[4] = |((fpexp_nv & rob2rt_write_valid) & rt2rob_write_ready) || zvtFpexp[4];
	assign rt2fcsr_write_data[3] = |((fpexp_dz & rob2rt_write_valid) & rt2rob_write_ready);
	assign rt2fcsr_write_data[2] = |((fpexp_of & rob2rt_write_valid) & rt2rob_write_ready) || zvtFpexp[2];
	assign rt2fcsr_write_data[1] = |((fpexp_uf & rob2rt_write_valid) & rt2rob_write_ready);
	assign rt2fcsr_write_data[0] = |((fpexp_nx & rob2rt_write_valid) & rt2rob_write_ready);
	always @(*) begin
		if (_sv2v_0)
			;
		if (trap_flag[0])
			rt2rob_write_ready[0] = vcsr2rt_write_ready;
		else if (rob2rt_write_data[183-:2] == 2'd1)
			rt2rob_write_ready[0] = vxsat2rt_ready[0] && fcsr2rt_ready[0];
		else
			rt2rob_write_ready[0] = (rob2rt_write_data[183-:2] == 2'd2 ? rvs2rt_write_ready[0] : frf2rt_write_ready[0] & fcsr2rt_ready[0]);
	end
	generate
		for (_gv_j_22 = 1; _gv_j_22 < 4; _gv_j_22 = _gv_j_22 + 1) begin : genblk3
			localparam j = _gv_j_22;
			always @(*) begin
				if (_sv2v_0)
					;
				if (rob2rt_write_data[(j * 356) + 183-:2] == 2'd1)
					rt2rob_write_ready[j] = rt2rob_write_ready[j - 1] & (vxsat2rt_ready[j] && fcsr2rt_ready[j]);
				else
					rt2rob_write_ready[j] = (rob2rt_write_data[(j * 356) + 183-:2] == 2'd2 ? rt2rob_write_ready[j - 1] & rvs2rt_write_ready[j] : (rt2rob_write_ready[j - 1] & frf2rt_write_ready[j]) & fcsr2rt_ready[j]);
			end
		end
		for (_gv_j_22 = 0; _gv_j_22 < 4; _gv_j_22 = _gv_j_22 + 1) begin : gen_rt2vrf_write
			localparam j = _gv_j_22;
			always @(*) begin
				if (_sv2v_0)
					;
				if (vrfres_valid[j]) begin
					rt2vrf_write_valid[j] = 1'b1;
					rt2vrf_write_data[(j * 181) + 180-:32] = rob2rt_write_data[(j * 356) + 355-:32];
					rt2vrf_write_data[(j * 181) + 148-:5] = w_addr[j * 5+:5];
					rt2vrf_write_data[(j * 181) + 143-:128] = vrfres[j * 128+:128];
					rt2vrf_write_data[(j * 181) + 15-:16] = vrfres_strobe[j * 16+:16];
				end
				else begin
					rt2vrf_write_valid[j] = 'b0;
					rt2vrf_write_data[j * 181+:181] = 'b0;
				end
			end
		end
		for (_gv_j_22 = 0; _gv_j_22 < 4; _gv_j_22 = _gv_j_22 + 1) begin : gen_rt2rob_write
			localparam j = _gv_j_22;
			always @(*) begin
				if (_sv2v_0)
					;
				if (w_xrf[j] | w_frf[j]) begin
					rt2xrf_write_valid[j] = w_xrf[j];
					rt2frf_write_valid[j] = w_frf[j];
					rt2rvs_write_data[(j * 73) + 72-:32] = rob2rt_write_data[(j * 356) + 355-:32];
					rt2rvs_write_data[(j * 73) + 40-:4] = rob2rt_write_data[(j * 356) + 323-:4];
					rt2rvs_write_data[(j * 73) + 36-:5] = w_addr[j * 5+:5];
					rt2rvs_write_data[(j * 73) + 31-:32] = w_data[(j * 128) + 31-:32];
				end
				else begin
					rt2xrf_write_valid[j] = 'b0;
					rt2frf_write_valid[j] = 'b0;
					rt2rvs_write_data[j * 73+:73] = 'b0;
				end
			end
		end
	endgenerate
	always @(*) begin
		if (_sv2v_0)
			;
		begin : sv2v_autoblock_2
			reg signed [31:0] j;
			for (j = 0; j < 4; j = j + 1)
				begin
					rvvrob2rt_valid[j] = ((rob2rt_write_valid[j] & rt2rob_write_ready[j]) & rob2rt_write_data[(j * 356) + 317]) & rob2rt_write_data[(j * 356) + 319];
					rvvrob2rt_data[j * 356+:356] = rob2rt_write_data[j * 356+:356];
					rvvrob2rt_data[(j * 356) + 317] = rvvrob2rt_valid[j];
					if (rob2rt_write_data[(j * 356) + 183-:2] == 2'd1) begin : sv2v_autoblock_3
						reg signed [31:0] i;
						for (i = 0; i < 16; i = i + 1)
							begin
								rvvrob2rt_data[(j * 356) + 181-:32] = {16 {2'b11}};
								rvvrob2rt_data[(j * 356) + (184 + (i * 8))+:8] = (vrfres_strobe[(j * 16) + i] ? vrfres[(j * 128) + (i * 8)+:8] : vrf_data[(rob2rt_write_data[(j * 356) + 316-:5] * 128) + (i * 8)+:8]);
							end
					end
				end
		end
	end
	initial _sv2v_0 = 0;
endmodule
