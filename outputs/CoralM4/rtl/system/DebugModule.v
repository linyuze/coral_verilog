// 原始实现  hdl/chisel/src/coralnpu/scalar/Debug.scala
// 直接子实例  Queue1_DebugModuleReqIO ×1   Queue1_DebugModuleRspIO ×1
module DebugModule (
	clock,
	reset,
	io_ext_req_ready,
	io_ext_req_valid,
	io_ext_req_bits_address,
	io_ext_req_bits_data,
	io_ext_req_bits_op,
	io_ext_rsp_ready,
	io_ext_rsp_valid,
	io_ext_rsp_bits_data,
	io_ext_rsp_bits_op,
	io_csr_valid,
	io_csr_bits_addr,
	io_csr_bits_index,
	io_csr_bits_rs1,
	io_csr_bits_op,
	io_csr_rs1,
	io_csr_rd_valid,
	io_csr_rd_bits,
	io_scalar_rd_ready,
	io_scalar_rd_valid,
	io_scalar_rd_bits_addr,
	io_scalar_rd_bits_data,
	io_scalar_rs_idx,
	io_scalar_rs_data,
	io_float_rd_valid,
	io_float_rd_addr,
	io_float_rd_data_mantissa,
	io_float_rd_data_exponent,
	io_float_rd_data_sign,
	io_float_rs_valid,
	io_float_rs_addr,
	io_float_rs_data_mantissa,
	io_float_rs_data_exponent,
	io_float_rs_data_sign,
	io_tlul_a_ready,
	io_tlul_a_valid,
	io_tlul_a_bits_opcode,
	io_tlul_a_bits_param,
	io_tlul_a_bits_size,
	io_tlul_a_bits_source,
	io_tlul_a_bits_address,
	io_tlul_a_bits_mask,
	io_tlul_a_bits_data,
	io_tlul_d_ready,
	io_tlul_d_valid,
	io_tlul_d_bits_opcode,
	io_tlul_d_bits_param,
	io_tlul_d_bits_size,
	io_tlul_d_bits_source,
	io_tlul_d_bits_sink,
	io_tlul_d_bits_data,
	io_tlul_d_bits_error,
	io_haltreq_0,
	io_resumereq_0,
	io_resumeack_0,
	io_ndmreset,
	io_halted_0,
	io_running_0,
	io_havereset_0
);
	input clock;
	input reset;
	output wire io_ext_req_ready;
	input io_ext_req_valid;
	input [31:0] io_ext_req_bits_address;
	input [31:0] io_ext_req_bits_data;
	input [1:0] io_ext_req_bits_op;
	input io_ext_rsp_ready;
	output wire io_ext_rsp_valid;
	output wire [31:0] io_ext_rsp_bits_data;
	output wire [1:0] io_ext_rsp_bits_op;
	output wire io_csr_valid;
	output wire [4:0] io_csr_bits_addr;
	output wire [11:0] io_csr_bits_index;
	output wire [4:0] io_csr_bits_rs1;
	output wire [1:0] io_csr_bits_op;
	output wire [31:0] io_csr_rs1;
	input io_csr_rd_valid;
	input [31:0] io_csr_rd_bits;
	input io_scalar_rd_ready;
	output wire io_scalar_rd_valid;
	output wire [4:0] io_scalar_rd_bits_addr;
	output wire [31:0] io_scalar_rd_bits_data;
	output wire [4:0] io_scalar_rs_idx;
	input [31:0] io_scalar_rs_data;
	output wire io_float_rd_valid;
	output wire [4:0] io_float_rd_addr;
	output wire [22:0] io_float_rd_data_mantissa;
	output wire [7:0] io_float_rd_data_exponent;
	output wire io_float_rd_data_sign;
	output wire io_float_rs_valid;
	output wire [4:0] io_float_rs_addr;
	input [22:0] io_float_rs_data_mantissa;
	input [7:0] io_float_rs_data_exponent;
	input io_float_rs_data_sign;
	input io_tlul_a_ready;
	output wire io_tlul_a_valid;
	output wire [2:0] io_tlul_a_bits_opcode;
	output wire [2:0] io_tlul_a_bits_param;
	output wire [3:0] io_tlul_a_bits_size;
	output wire [5:0] io_tlul_a_bits_source;
	output wire [31:0] io_tlul_a_bits_address;
	output wire [15:0] io_tlul_a_bits_mask;
	output wire [127:0] io_tlul_a_bits_data;
	output wire io_tlul_d_ready;
	input io_tlul_d_valid;
	input [2:0] io_tlul_d_bits_opcode;
	input [2:0] io_tlul_d_bits_param;
	input [3:0] io_tlul_d_bits_size;
	input [5:0] io_tlul_d_bits_source;
	input io_tlul_d_bits_sink;
	input [127:0] io_tlul_d_bits_data;
	input io_tlul_d_bits_error;
	output wire io_haltreq_0;
	output wire io_resumereq_0;
	input io_resumeack_0;
	output wire io_ndmreset;
	input io_halted_0;
	input io_running_0;
	input io_havereset_0;
	wire io_float_rd_valid_0;
	wire io_scalar_rd_valid_0;
	wire _io_ext_rsp_q_io_enq_ready;
	wire _req_q_io_deq_valid;
	wire [31:0] _req_q_io_deq_bits_address;
	wire [31:0] _req_q_io_deq_bits_data;
	wire [1:0] _req_q_io_deq_bits_op;
	wire [7:0] _GEN = 8'hf4;
	reg haltreq_0;
	reg resumereq_0;
	reg resumeack_0;
	reg [31:0] dmcontrol;
	reg [31:0] data0;
	reg [31:0] data1;
	reg [31:0] cmderr;
	wire _rsp_map_bits_rspBits_data_T_6 = _req_q_io_deq_bits_address == 32'h00000010;
	wire _rsp_map_bits_rspBits_op_T_53 = _req_q_io_deq_bits_op == 2'h2;
	wire _rsp_map_bits_rspBits_data_T_21 = _req_q_io_deq_bits_address == 32'h00000017;
	wire abstractCmdValid = (_req_q_io_deq_valid & _rsp_map_bits_rspBits_op_T_53) & _rsp_map_bits_rspBits_data_T_21;
	wire cmdtypeIsAccessMemory = _req_q_io_deq_bits_data[31:24] == 8'h02;
	wire regnoIsCsr = _req_q_io_deq_bits_data[15:0] < 16'h1000;
	wire regnoIsScalar = |_req_q_io_deq_bits_data[15:12] & (_req_q_io_deq_bits_data[15:0] < 16'h1020);
	wire regnoIsFloat = (_req_q_io_deq_bits_data[15:0] > 16'h101f) & (_req_q_io_deq_bits_data[15:0] < 16'h1040);
	wire regnoInvalid = (|_req_q_io_deq_bits_data[15:12] & ~regnoIsScalar) & ~regnoIsFloat;
	reg memTxInFlight;
	reg memTxOrphaned;
	wire memCmdActive = (abstractCmdValid & cmdtypeIsAccessMemory) & io_halted_0;
	wire _io_tlul_d_ready_T = memCmdActive & memTxInFlight;
	wire _abstractCmdCompleteFloat_T_3 = ~(|_req_q_io_deq_bits_data[31:24]) & regnoIsFloat;
	wire _abstractCmdComplete_T_8 = ~(|_req_q_io_deq_bits_data[31:24]) & regnoIsScalar;
	wire abstractCmdComplete = (abstractCmdValid & (((((((~(|_req_q_io_deq_bits_data[31:24]) & regnoInvalid) | ((~(|_req_q_io_deq_bits_data[31:24]) & regnoIsCsr) & io_csr_rd_valid)) | ((_abstractCmdComplete_T_8 & io_scalar_rd_ready) & io_scalar_rd_valid_0)) | (_abstractCmdComplete_T_8 & ~_req_q_io_deq_bits_data[16])) | ((_io_tlul_d_ready_T & ~memTxOrphaned) & io_tlul_d_valid)) | (_abstractCmdCompleteFloat_T_3 & io_float_rd_valid_0)) | (_abstractCmdCompleteFloat_T_3 & ~_req_q_io_deq_bits_data[16]))) | ~io_halted_0;
	wire _io_float_rs_valid_T = io_halted_0 & abstractCmdValid;
	wire _rsp_map_bits_rspBits_data_T_15 = _req_q_io_deq_bits_address == 32'h00000016;
	wire _rsp_map_bits_rspBits_data_T_22 = _req_q_io_deq_bits_op == 2'h1;
	assign io_scalar_rd_valid_0 = ((_io_float_rs_valid_T & ~(|_req_q_io_deq_bits_data[31:24])) & regnoIsScalar) & _req_q_io_deq_bits_data[16];
	assign io_float_rd_valid_0 = ((_io_float_rs_valid_T & ~(|_req_q_io_deq_bits_data[31:24])) & regnoIsFloat) & _req_q_io_deq_bits_data[16];
	wire _rsp_map_bits_rspBits_data_T = _req_q_io_deq_bits_address == 32'h00000004;
	wire _rsp_map_bits_rspBits_data_T_3 = _req_q_io_deq_bits_address == 32'h00000005;
	wire _rsp_map_bits_rspBits_data_T_9 = _req_q_io_deq_bits_address == 32'h00000011;
	wire _rsp_map_bits_rspBits_data_T_12 = _req_q_io_deq_bits_address == 32'h00000012;
	wire req_q_io_deq_ready = _io_ext_rsp_q_io_enq_ready & (~abstractCmdValid | abstractCmdComplete);
	wire [30:0] _GEN_0 = {27'h0000000, data1[3:0]};
	wire [30:0] _strobe_T_3 = 31'h00000001 << _GEN_0;
	wire [30:0] _strobe_T_7 = 31'h00000003 << _GEN_0;
	wire [30:0] _strobe_T_11 = 31'h0000000f << _GEN_0;
	wire [254:0] _writeDataBits_T_1 = {223'h00000000000000000000000000000000000000000000000000000000, data0} << {248'h00000000000000000000000000000000000000000000000000000000000000, data1[3:0], 3'h0};
	wire [1:0] _isAligned_T_1 = data1[1:0] & _GEN[_req_q_io_deq_bits_data[21:20] * 2+:2];
	wire io_tlul_a_valid_0 = memCmdActive & ~memTxInFlight;
	wire io_tlul_d_ready_0 = ~(_io_tlul_d_ready_T & ~memTxOrphaned) | _io_ext_rsp_q_io_enq_ready;
	wire [127:0] _data0ReadData_T = io_tlul_d_bits_data >> {121'h0000000000000000000000000000000, data1[3:0], 3'h0};
	wire _abstractcs_wvalid_T = req_q_io_deq_ready & _req_q_io_deq_valid;
	wire dmcontrol_wvalid = (_abstractcs_wvalid_T & _rsp_map_bits_rspBits_data_T_6) & _rsp_map_bits_rspBits_op_T_53;
	wire _memRespFire_T_3 = io_tlul_d_ready_0 & io_tlul_d_valid;
	wire _memTxOrphaned_T_1 = io_tlul_a_ready & io_tlul_a_valid_0;
	wire memRespFire = (_io_tlul_d_ready_T & ~memTxOrphaned) & _memRespFire_T_3;
	wire _data1_T_12 = abstractCmdComplete & ~(|_req_q_io_deq_bits_data[31:24]);
	always @(posedge clock or posedge reset)
		if (reset) begin
			haltreq_0 <= 1'h0;
			resumereq_0 <= 1'h0;
			resumeack_0 <= 1'h0;
			dmcontrol <= 32'h00000001;
			data0 <= 32'h00000000;
			data1 <= 32'h00000000;
			cmderr <= 32'h00000000;
			memTxInFlight <= 1'h0;
			memTxOrphaned <= 1'h0;
		end
		else begin
			if (dmcontrol_wvalid) begin
				haltreq_0 <= _req_q_io_deq_bits_data[31];
				dmcontrol <= {dmcontrol[31:26], (_req_q_io_deq_bits_data[25:6] == (20'h00000) ? _req_q_io_deq_bits_data[25:6] : 20'h00001), dmcontrol[5:2], _req_q_io_deq_bits_data[1:0]};
			end
			resumereq_0 <= (dmcontrol_wvalid ? _req_q_io_deq_bits_data[30] : ~io_resumeack_0 & resumereq_0);
			resumeack_0 <= ~haltreq_0 & (io_resumeack_0 | resumeack_0);
			if ((_req_q_io_deq_valid & _rsp_map_bits_rspBits_data_T) & _rsp_map_bits_rspBits_op_T_53)
				data0 <= _req_q_io_deq_bits_data;
			else if (((((_data1_T_12 & io_halted_0) & _req_q_io_deq_valid) & ~_req_q_io_deq_bits_data[16]) & regnoIsCsr) & io_csr_rd_valid)
				data0 <= io_csr_rd_bits;
			else if ((((_data1_T_12 & io_halted_0) & _req_q_io_deq_valid) & ~_req_q_io_deq_bits_data[16]) & regnoIsScalar)
				data0 <= io_scalar_rs_data;
			else if ((((_data1_T_12 & io_halted_0) & _req_q_io_deq_valid) & ~_req_q_io_deq_bits_data[16]) & regnoIsFloat)
				data0 <= {io_float_rs_data_sign, io_float_rs_data_exponent, io_float_rs_data_mantissa};
			else if ((memRespFire & ~_req_q_io_deq_bits_data[16]) & ~io_tlul_d_bits_error)
				data0 <= _data0ReadData_T[31:0];
			else if (dmcontrol[0])
				;
			else
				data0 <= 32'h00000000;
			if ((_req_q_io_deq_valid & _rsp_map_bits_rspBits_data_T_3) & _rsp_map_bits_rspBits_op_T_53)
				data1 <= _req_q_io_deq_bits_data;
			else if ((((((_data1_T_12 & io_halted_0) & _req_q_io_deq_valid) & ~_req_q_io_deq_bits_data[16]) & regnoIsCsr) & io_csr_rd_valid) | ((((_data1_T_12 & io_halted_0) & _req_q_io_deq_valid) & ~_req_q_io_deq_bits_data[16]) & regnoIsScalar))
				data1 <= 32'h00000000;
			else if ((memRespFire & _req_q_io_deq_bits_data[19]) & ~io_tlul_d_bits_error)
				data1 <= data1 + {24'h000000, 8'h01 << _req_q_io_deq_bits_data[22:20]};
			if ((_abstractcs_wvalid_T & _rsp_map_bits_rspBits_data_T_15) & _rsp_map_bits_rspBits_op_T_53)
				cmderr <= {29'h00000000, cmderr[2:0] & ~_req_q_io_deq_bits_data[10:8]};
			else if (abstractCmdValid & ~io_halted_0)
				cmderr <= 32'h00000004;
			else if (((abstractCmdValid & ~(|_req_q_io_deq_bits_data[31:24])) & |{_rsp_map_bits_rspBits_op_T_53, _rsp_map_bits_rspBits_data_T_22}) & (_req_q_io_deq_bits_data[22:20] != 3'h2))
				cmderr <= 32'h00000002;
			else if (memRespFire & io_tlul_d_bits_error)
				cmderr <= 32'h00000005;
			else if (dmcontrol[0])
				;
			else
				cmderr <= 32'h00000000;
			memTxInFlight <= ~_memRespFire_T_3 & (_memTxOrphaned_T_1 | memTxInFlight);
			memTxOrphaned <= ~(_memRespFire_T_3 | _memTxOrphaned_T_1) & ((memTxInFlight & ~memCmdActive) | memTxOrphaned);
		end
	Queue1_DebugModuleReqIO req_q(
		.clock(clock),
		.reset(reset),
		.io_enq_ready(io_ext_req_ready),
		.io_enq_valid(io_ext_req_valid),
		.io_enq_bits_address(io_ext_req_bits_address),
		.io_enq_bits_data(io_ext_req_bits_data),
		.io_enq_bits_op(io_ext_req_bits_op),
		.io_deq_ready(req_q_io_deq_ready),
		.io_deq_valid(_req_q_io_deq_valid),
		.io_deq_bits_address(_req_q_io_deq_bits_address),
		.io_deq_bits_data(_req_q_io_deq_bits_data),
		.io_deq_bits_op(_req_q_io_deq_bits_op)
	);
	Queue1_DebugModuleRspIO io_ext_rsp_q(
		.clock(clock),
		.reset(reset),
		.io_enq_ready(_io_ext_rsp_q_io_enq_ready),
		.io_enq_valid(_req_q_io_deq_valid & (~abstractCmdValid | abstractCmdComplete)),
		.io_enq_bits_data((_rsp_map_bits_rspBits_data_T & _rsp_map_bits_rspBits_data_T_22 ? data0 : (_rsp_map_bits_rspBits_data_T_3 & _rsp_map_bits_rspBits_data_T_22 ? data1 : (_rsp_map_bits_rspBits_data_T_6 & _rsp_map_bits_rspBits_data_T_22 ? dmcontrol : (_rsp_map_bits_rspBits_data_T_9 & _rsp_map_bits_rspBits_data_T_22 ? {14'h0000, {2 {resumeack_0}}, 4'h0, {2 {io_running_0}}, {2 {io_halted_0}}, 8'h83} : (_rsp_map_bits_rspBits_data_T_12 & _rsp_map_bits_rspBits_data_T_22 ? 32'h002007b4 : (_rsp_map_bits_rspBits_data_T_15 & _rsp_map_bits_rspBits_data_T_22 ? {cmderr[23:0], 8'h01} : 32'h00000000))))))),
		.io_enq_bits_op((((((((_rsp_map_bits_rspBits_data_T & |{_rsp_map_bits_rspBits_op_T_53, _rsp_map_bits_rspBits_data_T_22}) | (_rsp_map_bits_rspBits_data_T_3 & |{_rsp_map_bits_rspBits_op_T_53, _rsp_map_bits_rspBits_data_T_22})) | (_rsp_map_bits_rspBits_data_T_6 & |{_rsp_map_bits_rspBits_op_T_53, _rsp_map_bits_rspBits_data_T_22})) | (_rsp_map_bits_rspBits_data_T_9 & |{_rsp_map_bits_rspBits_op_T_53, _rsp_map_bits_rspBits_data_T_22})) | (_rsp_map_bits_rspBits_data_T_12 & |{_rsp_map_bits_rspBits_op_T_53, _rsp_map_bits_rspBits_data_T_22})) | (_rsp_map_bits_rspBits_data_T_15 & |{_rsp_map_bits_rspBits_op_T_53, _rsp_map_bits_rspBits_data_T_22})) | ((_req_q_io_deq_bits_address == 32'h00000038) & |{_rsp_map_bits_rspBits_op_T_53, _rsp_map_bits_rspBits_data_T_22}) ? 2'h0 : (((_rsp_map_bits_rspBits_data_T_21 & ~(|_req_q_io_deq_bits_data[31:24])) & |{_rsp_map_bits_rspBits_op_T_53, _rsp_map_bits_rspBits_data_T_22}) & regnoInvalid ? 2'h2 : (((_rsp_map_bits_rspBits_data_T_21 & ~(|_req_q_io_deq_bits_data[31:24])) & |{_rsp_map_bits_rspBits_op_T_53, _rsp_map_bits_rspBits_data_T_22}) | (_rsp_map_bits_rspBits_data_T_21 & cmdtypeIsAccessMemory) ? 2'h0 : 2'h3)))),
		.io_deq_ready(io_ext_rsp_ready),
		.io_deq_valid(io_ext_rsp_valid),
		.io_deq_bits_data(io_ext_rsp_bits_data),
		.io_deq_bits_op(io_ext_rsp_bits_op)
	);
	assign io_csr_valid = (_io_float_rs_valid_T & ~(|_req_q_io_deq_bits_data[31:24])) & regnoIsCsr;
	assign io_csr_bits_addr = 5'h00;
	assign io_csr_bits_index = _req_q_io_deq_bits_data[11:0];
	assign io_csr_bits_rs1 = 5'h00;
	assign io_csr_bits_op = {~_req_q_io_deq_bits_data[16], 1'h0};
	assign io_csr_rs1 = (_req_q_io_deq_bits_data[16] ? data0 : 32'h00000000);
	assign io_scalar_rd_valid = io_scalar_rd_valid_0;
	assign io_scalar_rd_bits_addr = _req_q_io_deq_bits_data[4:0];
	assign io_scalar_rd_bits_data = data0;
	assign io_scalar_rs_idx = (((_io_float_rs_valid_T & ~(|_req_q_io_deq_bits_data[31:24])) & regnoIsScalar) & ~_req_q_io_deq_bits_data[16] ? _req_q_io_deq_bits_data[4:0] : 5'h00);
	assign io_float_rd_valid = io_float_rd_valid_0;
	assign io_float_rd_addr = _req_q_io_deq_bits_data[4:0];
	assign io_float_rd_data_mantissa = data0[22:0];
	assign io_float_rd_data_exponent = data0[30:23];
	assign io_float_rd_data_sign = data0[31];
	assign io_float_rs_valid = ((_io_float_rs_valid_T & ~(|_req_q_io_deq_bits_data[31:24])) & regnoIsFloat) & ~_req_q_io_deq_bits_data[16];
	assign io_float_rs_addr = _req_q_io_deq_bits_data[4:0];
	assign io_tlul_a_valid = io_tlul_a_valid_0;
	assign io_tlul_a_bits_opcode = (_req_q_io_deq_bits_data[16] ? 3'h1 : 3'h4);
	assign io_tlul_a_bits_param = 3'h0;
	assign io_tlul_a_bits_size = (|_isAligned_T_1 ? 4'h4 : {2'h0, _req_q_io_deq_bits_data[21:20]});
	assign io_tlul_a_bits_source = 6'h00;
	assign io_tlul_a_bits_address = (|_isAligned_T_1 ? {data1[31:4], 4'h0} : data1);
	assign io_tlul_a_bits_mask = (~_req_q_io_deq_bits_data[16] & |_isAligned_T_1 ? 16'hffff : (_req_q_io_deq_bits_data[22:20] == (3'h0) ? _strobe_T_3[15:0] : (_req_q_io_deq_bits_data[22:20] == (3'h1) ? _strobe_T_7[15:0] : (_req_q_io_deq_bits_data[22:20] == (3'h2) ? _strobe_T_11[15:0] : 16'hffff))));
	assign io_tlul_a_bits_data = (_req_q_io_deq_bits_data[16] ? _writeDataBits_T_1[127:0] : 128'h00000000000000000000000000000000);
	assign io_tlul_d_ready = io_tlul_d_ready_0;
	assign io_haltreq_0 = haltreq_0;
	assign io_resumereq_0 = resumereq_0;
	assign io_ndmreset = dmcontrol[1];
endmodule
