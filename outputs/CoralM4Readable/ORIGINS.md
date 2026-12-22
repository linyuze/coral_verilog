# Coral M4 模块来源索引

范围为 chip.f 的 330 个设计文件，不含 sim 下的验证代码。按实现路径分组，模块数不代表面积占比。点击模块名可打开 Verilog。

## 手写或重组（10）

| 模块 | 目录 | 补充说明 |
| --- | --- | --- |
| [CoralM4](rtl/CoralM4.v) | rtl | 重组 CoreAxi.scala 的 AXI 顶层 |
| [M4Core](rtl/core/M4Core.v) | rtl/core | 重组 Core.scala 的计算核心 |
| [Mlu](rtl/core/scalar/Mlu.v) | rtl/core/scalar | 按 scalar/Mlu.scala 手写，替代自动生成版 |
| [M4Control](rtl/system/M4Control.v) | rtl/system | 按 CoreAxi.scala 重组 |
| [M4Debug](rtl/system/M4Debug.v) | rtl/system | 按 CoreAxi.scala 重组 |
| [M4External](rtl/system/M4External.v) | rtl/system | 按 CoreAxi.scala 重组 |
| [M4Fabric](rtl/system/M4Fabric.v) | rtl/system | 按 CoreAxi.scala 重组 |
| [M4Host](rtl/system/M4Host.v) | rtl/system | 按 CoreAxi.scala 重组 |
| [M4Memory](rtl/system/M4Memory.v) | rtl/system | 按 CoreAxi.scala 重组 |
| [M4TileRetire](rtl/core/matrix/M4TileRetire.v) | rtl/core/matrix | 从 zvt.sv 提取的退休行选择逻辑 |

## 原 Verilog / SV（220）

| 模块 | 目录 | 补充说明 |
| --- | --- | --- |
| [Aligner_129BA](rtl/common/Aligner_129BA.v) | rtl/common |  |
| [Aligner_A2951](rtl/common/Aligner_A2951.v) | rtl/common |  |
| [adder](rtl/common/adder.v) | rtl/common |  |
| [arb_round_robin](rtl/common/arb_round_robin.v) | rtl/common |  |
| [arb_round_robin_88DA4](rtl/common/arb_round_robin_88DA4.v) | rtl/common |  |
| [barrel_shifter](rtl/common/barrel_shifter.v) | rtl/common |  |
| [cdffr](rtl/common/cdffr.v) | rtl/common |  |
| [cdffr_0A44B](rtl/common/cdffr_0A44B.v) | rtl/common |  |
| [cdffr_11373_7E1C7](rtl/common/cdffr_11373_7E1C7.v) | rtl/common |  |
| [cdffr_21D0E](rtl/common/cdffr_21D0E.v) | rtl/common |  |
| [cdffr_32FC7](rtl/common/cdffr_32FC7.v) | rtl/common |  |
| [cdffr_516E9_3CA87](rtl/common/cdffr_516E9_3CA87.v) | rtl/common |  |
| [cdffr_617CC](rtl/common/cdffr_617CC.v) | rtl/common |  |
| [cdffr_619B1_5049D](rtl/common/cdffr_619B1_5049D.v) | rtl/common |  |
| [cdffr_62329](rtl/common/cdffr_62329.v) | rtl/common |  |
| [cdffr_658CF](rtl/common/cdffr_658CF.v) | rtl/common |  |
| [cdffr_793AE](rtl/common/cdffr_793AE.v) | rtl/common |  |
| [cdffr_86348](rtl/common/cdffr_86348.v) | rtl/common |  |
| [cdffr_9FE4B_7C73C](rtl/common/cdffr_9FE4B_7C73C.v) | rtl/common |  |
| [clz](rtl/common/clz.v) | rtl/common |  |
| [control_mvp](rtl/common/control_mvp.v) | rtl/common |  |
| [dff](rtl/common/dff.v) | rtl/common |  |
| [div_sqrt_mvp_wrapper](rtl/common/div_sqrt_mvp_wrapper.v) | rtl/common |  |
| [div_sqrt_top_mvp](rtl/common/div_sqrt_top_mvp.v) | rtl/common |  |
| [edff_04A19](rtl/common/edff_04A19.v) | rtl/common |  |
| [edff_0A9DE](rtl/common/edff_0A9DE.v) | rtl/common |  |
| [edff_14203_B75AB](rtl/common/edff_14203_B75AB.v) | rtl/common |  |
| [edff_2245F](rtl/common/edff_2245F.v) | rtl/common |  |
| [edff_24540_C29FE](rtl/common/edff_24540_C29FE.v) | rtl/common |  |
| [edff_24E3B](rtl/common/edff_24E3B.v) | rtl/common |  |
| [edff_2E585](rtl/common/edff_2E585.v) | rtl/common |  |
| [edff_2d](rtl/common/edff_2d.v) | rtl/common |  |
| [edff_308E3_04E8E](rtl/common/edff_308E3_04E8E.v) | rtl/common |  |
| [edff_3594E](rtl/common/edff_3594E.v) | rtl/common |  |
| [edff_3770F](rtl/common/edff_3770F.v) | rtl/common |  |
| [edff_3A5D8](rtl/common/edff_3A5D8.v) | rtl/common |  |
| [edff_56AC8](rtl/common/edff_56AC8.v) | rtl/common |  |
| [edff_59679](rtl/common/edff_59679.v) | rtl/common |  |
| [edff_612E3](rtl/common/edff_612E3.v) | rtl/common |  |
| [edff_6995A_D2FD9](rtl/common/edff_6995A_D2FD9.v) | rtl/common |  |
| [edff_749BE](rtl/common/edff_749BE.v) | rtl/common |  |
| [edff_766F5](rtl/common/edff_766F5.v) | rtl/common |  |
| [edff_7F4C4](rtl/common/edff_7F4C4.v) | rtl/common |  |
| [edff_81961](rtl/common/edff_81961.v) | rtl/common |  |
| [edff_841C7](rtl/common/edff_841C7.v) | rtl/common |  |
| [edff_8D3DA](rtl/common/edff_8D3DA.v) | rtl/common |  |
| [edff_9270B](rtl/common/edff_9270B.v) | rtl/common |  |
| [edff_A0ABF](rtl/common/edff_A0ABF.v) | rtl/common |  |
| [edff_A843A](rtl/common/edff_A843A.v) | rtl/common |  |
| [edff_AF91E_FAAC3](rtl/common/edff_AF91E_FAAC3.v) | rtl/common |  |
| [edff_B0664_2D17D](rtl/common/edff_B0664_2D17D.v) | rtl/common |  |
| [edff_B6C8D_361DC](rtl/common/edff_B6C8D_361DC.v) | rtl/common |  |
| [edff_C4DB9_54E65](rtl/common/edff_C4DB9_54E65.v) | rtl/common |  |
| [edff_CA154](rtl/common/edff_CA154.v) | rtl/common |  |
| [edff_CA450](rtl/common/edff_CA450.v) | rtl/common |  |
| [edff_CABA5](rtl/common/edff_CABA5.v) | rtl/common |  |
| [edff_D401E](rtl/common/edff_D401E.v) | rtl/common |  |
| [edff_E977D](rtl/common/edff_E977D.v) | rtl/common |  |
| [edff_E9D3D_66D1E](rtl/common/edff_E9D3D_66D1E.v) | rtl/common |  |
| [edff_EA5AF_BE687](rtl/common/edff_EA5AF_BE687.v) | rtl/common |  |
| [edff_F5176_829FA](rtl/common/edff_F5176_829FA.v) | rtl/common |  |
| [fmalza](rtl/common/fmalza.v) | rtl/common |  |
| [gated_clk_cell](rtl/common/gated_clk_cell.v) | rtl/common |  |
| [handshake_ff_08A7A](rtl/common/handshake_ff_08A7A.v) | rtl/common |  |
| [handshake_ff_5F6B9](rtl/common/handshake_ff_5F6B9.v) | rtl/common |  |
| [handshake_ff_7FB7A_FA603](rtl/common/handshake_ff_7FB7A_FA603.v) | rtl/common |  |
| [handshake_ff_E3ED5](rtl/common/handshake_ff_E3ED5.v) | rtl/common |  |
| [handshake_fifo](rtl/common/handshake_fifo.v) | rtl/common |  |
| [handshake_multistage_ctrl](rtl/common/handshake_multistage_ctrl.v) | rtl/common |  |
| [intdivider](rtl/common/intdivider.v) | rtl/common |  |
| [iteration_div_sqrt_mvp](rtl/common/iteration_div_sqrt_mvp.v) | rtl/common |  |
| [lzc](rtl/common/lzc.v) | rtl/common |  |
| [multi_fifo_04A72](rtl/common/multi_fifo_04A72.v) | rtl/common |  |
| [multi_fifo_057D7](rtl/common/multi_fifo_057D7.v) | rtl/common |  |
| [multi_fifo_1BD41](rtl/common/multi_fifo_1BD41.v) | rtl/common |  |
| [multi_fifo_27F70](rtl/common/multi_fifo_27F70.v) | rtl/common |  |
| [multi_fifo_2C795](rtl/common/multi_fifo_2C795.v) | rtl/common |  |
| [multi_fifo_36B06](rtl/common/multi_fifo_36B06.v) | rtl/common |  |
| [multi_fifo_36D77](rtl/common/multi_fifo_36D77.v) | rtl/common |  |
| [multi_fifo_89CA6](rtl/common/multi_fifo_89CA6.v) | rtl/common |  |
| [multi_fifo_98AD6](rtl/common/multi_fifo_98AD6.v) | rtl/common |  |
| [multi_fifo_9990B](rtl/common/multi_fifo_9990B.v) | rtl/common |  |
| [multi_fifo_9C7A4](rtl/common/multi_fifo_9C7A4.v) | rtl/common |  |
| [multi_fifo_A05F0](rtl/common/multi_fifo_A05F0.v) | rtl/common |  |
| [multi_fifo_ABB4F](rtl/common/multi_fifo_ABB4F.v) | rtl/common |  |
| [multi_fifo_C73F3](rtl/common/multi_fifo_C73F3.v) | rtl/common |  |
| [multi_fifo_C7E7C](rtl/common/multi_fifo_C7E7C.v) | rtl/common |  |
| [multi_fifo_CA2A0](rtl/common/multi_fifo_CA2A0.v) | rtl/common |  |
| [multi_fifo_F5294](rtl/common/multi_fifo_F5294.v) | rtl/common |  |
| [multi_fifo_F5B84](rtl/common/multi_fifo_F5B84.v) | rtl/common |  |
| [multi_fifo_FBDE4](rtl/common/multi_fifo_FBDE4.v) | rtl/common |  |
| [multi_fifo_FE462](rtl/common/multi_fifo_FE462.v) | rtl/common |  |
| [norm_div_sqrt_mvp](rtl/common/norm_div_sqrt_mvp.v) | rtl/common |  |
| [nrbd_nrsc_mvp](rtl/common/nrbd_nrsc_mvp.v) | rtl/common |  |
| [pa_fdsu_ctrl](rtl/common/pa_fdsu_ctrl.v) | rtl/common |  |
| [pa_fdsu_ff1](rtl/common/pa_fdsu_ff1.v) | rtl/common |  |
| [pa_fdsu_pack_single](rtl/common/pa_fdsu_pack_single.v) | rtl/common |  |
| [pa_fdsu_prepare](rtl/common/pa_fdsu_prepare.v) | rtl/common |  |
| [pa_fdsu_round_single](rtl/common/pa_fdsu_round_single.v) | rtl/common |  |
| [pa_fdsu_special](rtl/common/pa_fdsu_special.v) | rtl/common |  |
| [pa_fdsu_srt_single](rtl/common/pa_fdsu_srt_single.v) | rtl/common |  |
| [pa_fdsu_top](rtl/common/pa_fdsu_top.v) | rtl/common |  |
| [pa_fpu_dp](rtl/common/pa_fpu_dp.v) | rtl/common |  |
| [pa_fpu_frbus](rtl/common/pa_fpu_frbus.v) | rtl/common |  |
| [pa_fpu_src_type](rtl/common/pa_fpu_src_type.v) | rtl/common |  |
| [preprocess_mvp](rtl/common/preprocess_mvp.v) | rtl/common |  |
| [priority_encoder_tree_node](rtl/common/priority_encoder_tree_node.v) | rtl/common |  |
| [rr_arb_tree_3ECCC_C4496](rtl/common/rr_arb_tree_3ECCC_C4496.v) | rtl/common |  |
| [rr_arb_tree_A5EF3_ED1F7](rtl/common/rr_arb_tree_A5EF3_ED1F7.v) | rtl/common |  |
| [RvvFrontEnd_B8E96](rtl/core/RvvFrontEnd_B8E96.v) | rtl/core | RvvFrontEnd.sv，重写异常优先级 |
| [ct_vfdsu_ctrl](rtl/core/float/ct_vfdsu_ctrl.v) | rtl/core/float |  |
| [ct_vfdsu_double](rtl/core/float/ct_vfdsu_double.v) | rtl/core/float |  |
| [ct_vfdsu_ff1](rtl/core/float/ct_vfdsu_ff1.v) | rtl/core/float |  |
| [ct_vfdsu_pack](rtl/core/float/ct_vfdsu_pack.v) | rtl/core/float |  |
| [ct_vfdsu_prepare](rtl/core/float/ct_vfdsu_prepare.v) | rtl/core/float |  |
| [ct_vfdsu_round](rtl/core/float/ct_vfdsu_round.v) | rtl/core/float |  |
| [ct_vfdsu_scalar_dp](rtl/core/float/ct_vfdsu_scalar_dp.v) | rtl/core/float |  |
| [ct_vfdsu_srt](rtl/core/float/ct_vfdsu_srt.v) | rtl/core/float |  |
| [ct_vfdsu_srt_radix16_bound_table](rtl/core/float/ct_vfdsu_srt_radix16_bound_table.v) | rtl/core/float |  |
| [ct_vfdsu_srt_radix16_with_sqrt](rtl/core/float/ct_vfdsu_srt_radix16_with_sqrt.v) | rtl/core/float |  |
| [ct_vfdsu_top](rtl/core/float/ct_vfdsu_top.v) | rtl/core/float |  |
| [fp_absaddsub](rtl/core/float/fp_absaddsub.v) | rtl/core/float |  |
| [fp_addfront](rtl/core/float/fp_addfront.v) | rtl/core/float |  |
| [fp_align](rtl/core/float/fp_align.v) | rtl/core/float |  |
| [fp_classifier](rtl/core/float/fp_classifier.v) | rtl/core/float |  |
| [fp_lza](rtl/core/float/fp_lza.v) | rtl/core/float |  |
| [fp_mulfront](rtl/core/float/fp_mulfront.v) | rtl/core/float |  |
| [fp_rounding](rtl/core/float/fp_rounding.v) | rtl/core/float |  |
| [fpnew_cast_multi_2E827_67072](rtl/core/float/fpnew_cast_multi_2E827_67072.v) | rtl/core/float |  |
| [fpnew_cast_multi_EAE5A](rtl/core/float/fpnew_cast_multi_EAE5A.v) | rtl/core/float |  |
| [fpnew_classifier](rtl/core/float/fpnew_classifier.v) | rtl/core/float |  |
| [fpnew_divsqrt_multi_E225A_B8CF6](rtl/core/float/fpnew_divsqrt_multi_E225A_B8CF6.v) | rtl/core/float |  |
| [fpnew_divsqrt_th_32_3DF01_FC8AC](rtl/core/float/fpnew_divsqrt_th_32_3DF01_FC8AC.v) | rtl/core/float |  |
| [fpnew_divsqrt_th_64_multi](rtl/core/float/fpnew_divsqrt_th_64_multi.v) | rtl/core/float |  |
| [fpnew_divsqrt_th_64_multi_6575A_19233](rtl/core/float/fpnew_divsqrt_th_64_multi_6575A_19233.v) | rtl/core/float |  |
| [fpnew_fma_EA93F](rtl/core/float/fpnew_fma_EA93F.v) | rtl/core/float |  |
| [fpnew_fma_multi](rtl/core/float/fpnew_fma_multi.v) | rtl/core/float |  |
| [fpnew_fma_multi_463D9](rtl/core/float/fpnew_fma_multi_463D9.v) | rtl/core/float |  |
| [fpnew_fma_multi_B5D6B_2D261](rtl/core/float/fpnew_fma_multi_B5D6B_2D261.v) | rtl/core/float |  |
| [fpnew_fma_multi_D4613](rtl/core/float/fpnew_fma_multi_D4613.v) | rtl/core/float |  |
| [fpnew_noncomp](rtl/core/float/fpnew_noncomp.v) | rtl/core/float |  |
| [fpnew_noncomp_4486B](rtl/core/float/fpnew_noncomp_4486B.v) | rtl/core/float |  |
| [fpnew_noncomp_7A6DD](rtl/core/float/fpnew_noncomp_7A6DD.v) | rtl/core/float |  |
| [fpnew_noncomp_DE16F](rtl/core/float/fpnew_noncomp_DE16F.v) | rtl/core/float |  |
| [fpnew_opgroup_block_37AAD](rtl/core/float/fpnew_opgroup_block_37AAD.v) | rtl/core/float |  |
| [fpnew_opgroup_fmt_slice_07650](rtl/core/float/fpnew_opgroup_fmt_slice_07650.v) | rtl/core/float |  |
| [fpnew_opgroup_multifmt_slice_23084](rtl/core/float/fpnew_opgroup_multifmt_slice_23084.v) | rtl/core/float |  |
| [fpnew_rounding](rtl/core/float/fpnew_rounding.v) | rtl/core/float |  |
| [fpnew_top](rtl/core/float/fpnew_top.v) | rtl/core/float |  |
| [zvt](rtl/core/matrix/zvt.v) | rtl/core/matrix | zvt.sv，拆出 M4TileRetire |
| [zvt_ctrl](rtl/core/matrix/zvt_ctrl.v) | rtl/core/matrix |  |
| [zvt_mt](rtl/core/matrix/zvt_mt.v) | rtl/core/matrix |  |
| [zvt_mt_reg](rtl/core/matrix/zvt_mt_reg.v) | rtl/core/matrix |  |
| [zvt_pe_adder](rtl/core/matrix/zvt_pe_adder.v) | rtl/core/matrix |  |
| [zvt_pe_adder_7ADD0](rtl/core/matrix/zvt_pe_adder_7ADD0.v) | rtl/core/matrix |  |
| [zvt_pe_adder_fp_lane](rtl/core/matrix/zvt_pe_adder_fp_lane.v) | rtl/core/matrix |  |
| [zvt_pe_adder_int_lane](rtl/core/matrix/zvt_pe_adder_int_lane.v) | rtl/core/matrix |  |
| [zvt_pe_array](rtl/core/matrix/zvt_pe_array.v) | rtl/core/matrix |  |
| [zvt_pe_block](rtl/core/matrix/zvt_pe_block.v) | rtl/core/matrix |  |
| [zvt_pe_mulbulk](rtl/core/matrix/zvt_pe_mulbulk.v) | rtl/core/matrix |  |
| [zvt_pe_mulbulk_5717B_3B701](rtl/core/matrix/zvt_pe_mulbulk_5717B_3B701.v) | rtl/core/matrix |  |
| [zvt_pe_mulbulk_fp_lane](rtl/core/matrix/zvt_pe_mulbulk_fp_lane.v) | rtl/core/matrix |  |
| [zvt_pe_mulbulk_int_lane](rtl/core/matrix/zvt_pe_mulbulk_int_lane.v) | rtl/core/matrix |  |
| [RvvCore_AE56B](rtl/core/vector/RvvCore_AE56B.v) | rtl/core/vector |  |
| [rvv_backend](rtl/core/vector/rvv_backend.v) | rtl/core/vector |  |
| [rvv_backend_alu](rtl/core/vector/rvv_backend_alu.v) | rtl/core/vector |  |
| [rvv_backend_alu_unit](rtl/core/vector/rvv_backend_alu_unit.v) | rtl/core/vector |  |
| [rvv_backend_alu_unit_addsub](rtl/core/vector/rvv_backend_alu_unit_addsub.v) | rtl/core/vector |  |
| [rvv_backend_alu_unit_execution_p1](rtl/core/vector/rvv_backend_alu_unit_execution_p1.v) | rtl/core/vector |  |
| [rvv_backend_alu_unit_mask](rtl/core/vector/rvv_backend_alu_unit_mask.v) | rtl/core/vector |  |
| [rvv_backend_alu_unit_mask_viota32](rtl/core/vector/rvv_backend_alu_unit_mask_viota32.v) | rtl/core/vector |  |
| [rvv_backend_alu_unit_mask_viota4](rtl/core/vector/rvv_backend_alu_unit_mask_viota4.v) | rtl/core/vector |  |
| [rvv_backend_alu_unit_mask_viota7](rtl/core/vector/rvv_backend_alu_unit_mask_viota7.v) | rtl/core/vector |  |
| [rvv_backend_alu_unit_other](rtl/core/vector/rvv_backend_alu_unit_other.v) | rtl/core/vector |  |
| [rvv_backend_alu_unit_shift](rtl/core/vector/rvv_backend_alu_unit_shift.v) | rtl/core/vector |  |
| [rvv_backend_arb](rtl/core/vector/rvv_backend_arb.v) | rtl/core/vector |  |
| [rvv_backend_arb_slice](rtl/core/vector/rvv_backend_arb_slice.v) | rtl/core/vector |  |
| [rvv_backend_decode](rtl/core/vector/rvv_backend_decode.v) | rtl/core/vector |  |
| [rvv_backend_decode_ctrl](rtl/core/vector/rvv_backend_decode_ctrl.v) | rtl/core/vector |  |
| [rvv_backend_decode_de2](rtl/core/vector/rvv_backend_decode_de2.v) | rtl/core/vector |  |
| [rvv_backend_decode_unit](rtl/core/vector/rvv_backend_decode_unit.v) | rtl/core/vector |  |
| [rvv_backend_decode_unit_ari](rtl/core/vector/rvv_backend_decode_unit_ari.v) | rtl/core/vector |  |
| [rvv_backend_decode_unit_ari_de2](rtl/core/vector/rvv_backend_decode_unit_ari_de2.v) | rtl/core/vector |  |
| [rvv_backend_decode_unit_de2](rtl/core/vector/rvv_backend_decode_unit_de2.v) | rtl/core/vector |  |
| [rvv_backend_decode_unit_lsu](rtl/core/vector/rvv_backend_decode_unit_lsu.v) | rtl/core/vector |  |
| [rvv_backend_decode_unit_lsu_de2](rtl/core/vector/rvv_backend_decode_unit_lsu_de2.v) | rtl/core/vector |  |
| [rvv_backend_dispatch](rtl/core/vector/rvv_backend_dispatch.v) | rtl/core/vector |  |
| [rvv_backend_dispatch_bypass](rtl/core/vector/rvv_backend_dispatch_bypass.v) | rtl/core/vector |  |
| [rvv_backend_dispatch_ctrl](rtl/core/vector/rvv_backend_dispatch_ctrl.v) | rtl/core/vector |  |
| [rvv_backend_dispatch_operand](rtl/core/vector/rvv_backend_dispatch_operand.v) | rtl/core/vector |  |
| [rvv_backend_dispatch_opr_byte_type](rtl/core/vector/rvv_backend_dispatch_opr_byte_type.v) | rtl/core/vector |  |
| [rvv_backend_dispatch_raw_uop_rob](rtl/core/vector/rvv_backend_dispatch_raw_uop_rob.v) | rtl/core/vector |  |
| [rvv_backend_dispatch_raw_uop_uop](rtl/core/vector/rvv_backend_dispatch_raw_uop_uop.v) | rtl/core/vector |  |
| [rvv_backend_dispatch_structure_hazard](rtl/core/vector/rvv_backend_dispatch_structure_hazard.v) | rtl/core/vector |  |
| [rvv_backend_div](rtl/core/vector/rvv_backend_div.v) | rtl/core/vector |  |
| [rvv_backend_div_unit](rtl/core/vector/rvv_backend_div_unit.v) | rtl/core/vector |  |
| [rvv_backend_falu](rtl/core/vector/rvv_backend_falu.v) | rtl/core/vector |  |
| [rvv_backend_falu_unit](rtl/core/vector/rvv_backend_falu_unit.v) | rtl/core/vector |  |
| [rvv_backend_fdiv_unit](rtl/core/vector/rvv_backend_fdiv_unit.v) | rtl/core/vector |  |
| [rvv_backend_fdiv_wrapper](rtl/core/vector/rvv_backend_fdiv_wrapper.v) | rtl/core/vector |  |
| [rvv_backend_freduction](rtl/core/vector/rvv_backend_freduction.v) | rtl/core/vector |  |
| [rvv_backend_lsu_remap](rtl/core/vector/rvv_backend_lsu_remap.v) | rtl/core/vector |  |
| [rvv_backend_mac_unit](rtl/core/vector/rvv_backend_mac_unit.v) | rtl/core/vector |  |
| [rvv_backend_mul_unit_mul8](rtl/core/vector/rvv_backend_mul_unit_mul8.v) | rtl/core/vector |  |
| [rvv_backend_mulmac](rtl/core/vector/rvv_backend_mulmac.v) | rtl/core/vector |  |
| [rvv_backend_pmtrdt](rtl/core/vector/rvv_backend_pmtrdt.v) | rtl/core/vector |  |
| [rvv_backend_pmtrdt_unit](rtl/core/vector/rvv_backend_pmtrdt_unit.v) | rtl/core/vector |  |
| [rvv_backend_pmtrdt_unit_permutation](rtl/core/vector/rvv_backend_pmtrdt_unit_permutation.v) | rtl/core/vector |  |
| [rvv_backend_pmtrdt_unit_reduction](rtl/core/vector/rvv_backend_pmtrdt_unit_reduction.v) | rtl/core/vector |  |
| [rvv_backend_pmtrdt_unit_reduction_alu](rtl/core/vector/rvv_backend_pmtrdt_unit_reduction_alu.v) | rtl/core/vector |  |
| [rvv_backend_retire](rtl/core/vector/rvv_backend_retire.v) | rtl/core/vector |  |
| [rvv_backend_retire_waw](rtl/core/vector/rvv_backend_retire_waw.v) | rtl/core/vector |  |
| [rvv_backend_rob](rtl/core/vector/rvv_backend_rob.v) | rtl/core/vector |  |
| [rvv_backend_sqrt7_rec7](rtl/core/vector/rvv_backend_sqrt7_rec7.v) | rtl/core/vector |  |
| [rvv_backend_sqrt7_rec7_70A14](rtl/core/vector/rvv_backend_sqrt7_rec7_70A14.v) | rtl/core/vector |  |
| [rvv_backend_vrf](rtl/core/vector/rvv_backend_vrf.v) | rtl/core/vector | 依据 rvv_backend_vrf.sv 重写写口和读口 |
| [rvv_backend_vrf_reg](rtl/core/vector/rvv_backend_vrf_reg.v) | rtl/core/vector |  |
| [ClockGate](rtl/system/ClockGate.v) | rtl/system |  |
| [RstSync](rtl/system/RstSync.v) | rtl/system |  |
| [Sram](rtl/system/Sram.v) | rtl/system | Sram.v，由 SramBlock.scala 引入 |

## Scala 内嵌 SV（3）

| 模块 | 目录 | 补充说明 |
| --- | --- | --- |
| [Aligner_171_4](rtl/common/Aligner_171_4.v) | rtl/common | common/Aligner.scala |
| [FloatCoreWrapper](rtl/core/float/FloatCoreWrapper.v) | rtl/core/float | float/FloatCore.scala |
| [RvvCoreWrapper](rtl/core/vector/RvvCoreWrapper.v) | rtl/core/vector | rvv/RvvCore.scala |

## 本轮分层重构（5）

保留原端口、必要的实例接线与部分组合表达式。DispatchV2 复用指令编码及合法性判断，LsuSuperSlot 复用部分分段、异常和写回条件。

| 模块 | 目录 | 参考来源 |
| --- | --- | --- |
| [SCore](rtl/core/scalar/SCore.v) | rtl/core/scalar | hdl/chisel/src/coralnpu/scalar/SCore.scala |
| [DispatchV2](rtl/core/scalar/DispatchV2.v) | rtl/core/scalar | hdl/chisel/src/coralnpu/scalar/Decode.scala |
| [LsuV3](rtl/core/scalar/LsuV3.v) | rtl/core/scalar | hdl/chisel/src/coralnpu/scalar/Lsu.scala |
| [LsuSuperSlot](rtl/core/scalar/LsuSuperSlot.v) | rtl/core/scalar | hdl/chisel/src/coralnpu/scalar/Lsu.scala |
| [RetirementBuffer](rtl/core/scalar/RetirementBuffer.v) | rtl/core/scalar | hdl/chisel/src/coralnpu/RetirementBuffer.scala |

## 前期功能改写与手写模板展开（92）

| 模块 | 目录 | 参考来源 |
| --- | --- | --- |
| [Arbiter2_AxiAddressGeneratorBeat](rtl/common/Arbiter2_AxiAddressGeneratorBeat.v) | rtl/common | 固定优先级仲裁模板 |
| [Arbiter2_CsrCmd](rtl/common/Arbiter2_CsrCmd.v) | rtl/common | 固定优先级仲裁模板 |
| [Arbiter2_TileLink_A_Channel](rtl/common/Arbiter2_TileLink_A_Channel.v) | rtl/common | 固定优先级仲裁模板 |
| [Arbiter2_TileLink_D_Channel](rtl/common/Arbiter2_TileLink_D_Channel.v) | rtl/common | 固定优先级仲裁模板 |
| [Arbiter3_TileLink_A_Channel](rtl/common/Arbiter3_TileLink_A_Channel.v) | rtl/common | 固定优先级仲裁模板 |
| [Arbiter3_TileLink_D_Channel](rtl/common/Arbiter3_TileLink_D_Channel.v) | rtl/common | 固定优先级仲裁模板 |
| [Arbiter4_TileLink_A_Channel](rtl/common/Arbiter4_TileLink_A_Channel.v) | rtl/common | 固定优先级仲裁模板 |
| [Arbiter4_TileLink_D_Channel](rtl/common/Arbiter4_TileLink_D_Channel.v) | rtl/common | 固定优先级仲裁模板 |
| [Arbiter5_RegfileWriteDataIO](rtl/common/Arbiter5_RegfileWriteDataIO.v) | rtl/common | 固定优先级仲裁模板 |
| [Arbiter5_TileLink_A_Channel](rtl/common/Arbiter5_TileLink_A_Channel.v) | rtl/common | 固定优先级仲裁模板 |
| [CircularBufferMulti](rtl/common/CircularBufferMulti.v) | rtl/common | hdl/chisel/src/common/CircularBufferMulti.scala |
| [CircularBufferMulti_1](rtl/common/CircularBufferMulti_1.v) | rtl/common | hdl/chisel/src/common/CircularBufferMulti.scala |
| [CircularBufferMulti_2](rtl/common/CircularBufferMulti_2.v) | rtl/common | hdl/chisel/src/common/CircularBufferMulti.scala |
| [CoralNPURRArbiter](rtl/common/CoralNPURRArbiter.v) | rtl/common | hdl/chisel/src/common/CoralNPUArbiter.scala |
| [CoralNPURRArbiter_1](rtl/common/CoralNPURRArbiter_1.v) | rtl/common | hdl/chisel/src/common/CoralNPUArbiter.scala |
| [IndexAllocatorShifting](rtl/common/IndexAllocatorShifting.v) | rtl/common | hdl/chisel/src/common/IndexAllocator.scala |
| [IndexAllocatorShifting_1](rtl/common/IndexAllocatorShifting_1.v) | rtl/common | hdl/chisel/src/common/IndexAllocator.scala |
| [Queue1_AxiAddress](rtl/common/Queue1_AxiAddress.v) | rtl/common | 通用队列模板 |
| [Queue1_AxiAddressGeneratorBeat](rtl/common/Queue1_AxiAddressGeneratorBeat.v) | rtl/common | 通用队列模板 |
| [Queue1_AxiWriteData](rtl/common/Queue1_AxiWriteData.v) | rtl/common | 通用队列模板 |
| [Queue1_DebugModuleReqIO](rtl/common/Queue1_DebugModuleReqIO.v) | rtl/common | 通用队列模板 |
| [Queue1_DebugModuleRspIO](rtl/common/Queue1_DebugModuleRspIO.v) | rtl/common | 通用队列模板 |
| [Queue1_FloatInstruction](rtl/common/Queue1_FloatInstruction.v) | rtl/common | 通用队列模板 |
| [Queue1_TileLink_D_ChannelBase](rtl/common/Queue1_TileLink_D_ChannelBase.v) | rtl/common | 通用队列模板 |
| [Queue1_TileLink_D_ChannelBase_2](rtl/common/Queue1_TileLink_D_ChannelBase_2.v) | rtl/common | 通用队列模板 |
| [Queue1_UInt1](rtl/common/Queue1_UInt1.v) | rtl/common | 通用队列模板 |
| [Queue1_UInt3](rtl/common/Queue1_UInt3.v) | rtl/common | 通用队列模板 |
| [Queue2_RegfileWriteDataIO](rtl/common/Queue2_RegfileWriteDataIO.v) | rtl/common | 通用队列模板 |
| [Queue2_TileLink_A_ChannelBase](rtl/common/Queue2_TileLink_A_ChannelBase.v) | rtl/common | 通用队列模板 |
| [Queue2_TileLink_D_Channel](rtl/common/Queue2_TileLink_D_Channel.v) | rtl/common | 通用队列模板 |
| [Queue2_TileLink_D_ChannelBase](rtl/common/Queue2_TileLink_D_ChannelBase.v) | rtl/common | 通用队列模板 |
| [Queue8_TxInfo](rtl/common/Queue8_TxInfo.v) | rtl/common | 通用队列模板 |
| [ram_2x135](rtl/common/ram_2x135.v) | rtl/common | 沿用基准端口 |
| [ram_2x146](rtl/common/ram_2x146.v) | rtl/common | 沿用基准端口 |
| [ram_2x193](rtl/common/ram_2x193.v) | rtl/common | 沿用基准端口 |
| [ram_2x37](rtl/common/ram_2x37.v) | rtl/common | 沿用基准端口 |
| [ram_size_8x4](rtl/common/ram_size_8x4.v) | rtl/common | 沿用基准端口 |
| [FRegfile](rtl/core/float/FRegfile.v) | rtl/core/float | hdl/chisel/src/coralnpu/scalar/FRegfile.scala |
| [FloatCore](rtl/core/float/FloatCore.v) | rtl/core/float | hdl/chisel/src/coralnpu/float/FloatCore.scala |
| [Alu](rtl/core/scalar/Alu.v) | rtl/core/scalar | hdl/chisel/src/coralnpu/scalar/Alu.scala |
| [Bru](rtl/core/scalar/Bru.v) | rtl/core/scalar | hdl/chisel/src/coralnpu/scalar/Bru.scala |
| [Bru_1](rtl/core/scalar/Bru_1.v) | rtl/core/scalar | hdl/chisel/src/coralnpu/scalar/Bru.scala |
| [Csr](rtl/core/scalar/Csr.v) | rtl/core/scalar | hdl/chisel/src/coralnpu/scalar/Csr.scala |
| [Dvu](rtl/core/scalar/Dvu.v) | rtl/core/scalar | hdl/chisel/src/coralnpu/scalar/Dvu.scala |
| [FaultManager](rtl/core/scalar/FaultManager.v) | rtl/core/scalar | hdl/chisel/src/coralnpu/scalar/FaultManager.scala |
| [FetchControl](rtl/core/scalar/FetchControl.v) | rtl/core/scalar | hdl/chisel/src/coralnpu/scalar/UncachedFetch.scala |
| [FetchReorderBuffer](rtl/core/scalar/FetchReorderBuffer.v) | rtl/core/scalar | hdl/chisel/src/coralnpu/scalar/UncachedFetch.scala |
| [Fetcher](rtl/core/scalar/Fetcher.v) | rtl/core/scalar | hdl/chisel/src/coralnpu/scalar/UncachedFetch.scala |
| [InstructionBuffer](rtl/core/scalar/InstructionBuffer.v) | rtl/core/scalar | hdl/chisel/src/common/InstructionBuffer.scala |
| [Regfile](rtl/core/scalar/Regfile.v) | rtl/core/scalar | hdl/chisel/src/coralnpu/scalar/Regfile.scala |
| [UncachedFetch](rtl/core/scalar/UncachedFetch.v) | rtl/core/scalar | hdl/chisel/src/coralnpu/scalar/UncachedFetch.scala |
| [RvvCoreShim](rtl/core/vector/RvvCoreShim.v) | rtl/core/vector | hdl/chisel/src/coralnpu/rvv/RvvCore.scala |
| [AxiAddressGenerator](rtl/system/AxiAddressGenerator.v) | rtl/system | hdl/chisel/src/bus/AxiAddressGenerator.scala |
| [AxiRead2TLUL](rtl/system/AxiRead2TLUL.v) | rtl/system | hdl/chisel/src/bus/AxiRead2TLUL.scala |
| [AxiWrite2TLUL](rtl/system/AxiWrite2TLUL.v) | rtl/system | hdl/chisel/src/bus/AxiWrite2TLUL.scala |
| [BankedDtcm](rtl/system/BankedDtcm.v) | rtl/system | hdl/chisel/src/coralnpu/BankedDtcm.scala |
| [BankedItcm](rtl/system/BankedItcm.v) | rtl/system | hdl/chisel/src/coralnpu/BankedItcm.scala |
| [CoreDomainTlulBridge](rtl/system/CoreDomainTlulBridge.v) | rtl/system | hdl/chisel/src/coralnpu/CoreDomainTlulBridge.scala |
| [CoreDomainTlulBridge_1](rtl/system/CoreDomainTlulBridge_1.v) | rtl/system | hdl/chisel/src/coralnpu/CoreDomainTlulBridge.scala |
| [CoreTlulCSR](rtl/system/CoreTlulCSR.v) | rtl/system | hdl/chisel/src/coralnpu/CoreTlulCSR.scala |
| [DebugModule](rtl/system/DebugModule.v) | rtl/system | hdl/chisel/src/coralnpu/scalar/Debug.scala |
| [ExtArbiter](rtl/system/ExtArbiter.v) | rtl/system | hdl/chisel/src/coralnpu/CoreAxi.scala |
| [RawTlulErrorResponder](rtl/system/RawTlulErrorResponder.v) | rtl/system | hdl/chisel/src/bus/RawTlulErrorResponder.scala |
| [RawTlulSram](rtl/system/RawTlulSram.v) | rtl/system | hdl/chisel/src/soc/RawTlulSram.scala |
| [RawTlulSram_1](rtl/system/RawTlulSram_1.v) | rtl/system | hdl/chisel/src/soc/RawTlulSram.scala |
| [RawTlulSram_2](rtl/system/RawTlulSram_2.v) | rtl/system | hdl/chisel/src/soc/RawTlulSram.scala |
| [RawTlulToSram](rtl/system/RawTlulToSram.v) | rtl/system | hdl/chisel/src/bus/RawTlulToSram.scala |
| [RawTlulToSram_2](rtl/system/RawTlulToSram_2.v) | rtl/system | hdl/chisel/src/bus/RawTlulToSram.scala |
| [Router](rtl/system/Router.v) | rtl/system | hdl/chisel/src/common/Router.scala |
| [Router_11](rtl/system/Router_11.v) | rtl/system | hdl/chisel/src/common/Router.scala |
| [Router_12](rtl/system/Router_12.v) | rtl/system | hdl/chisel/src/common/Router.scala |
| [Router_14](rtl/system/Router_14.v) | rtl/system | hdl/chisel/src/common/Router.scala |
| [Router_15](rtl/system/Router_15.v) | rtl/system | hdl/chisel/src/common/Router.scala |
| [Router_16](rtl/system/Router_16.v) | rtl/system | hdl/chisel/src/common/Router.scala |
| [Router_17](rtl/system/Router_17.v) | rtl/system | hdl/chisel/src/common/Router.scala |
| [Router_4](rtl/system/Router_4.v) | rtl/system | hdl/chisel/src/common/Router.scala |
| [Router_6](rtl/system/Router_6.v) | rtl/system | hdl/chisel/src/common/Router.scala |
| [SRAM_1024x128](rtl/system/SRAM_1024x128.v) | rtl/system | 沿用基准端口 |
| [SRAM_1024x128_1](rtl/system/SRAM_1024x128_1.v) | rtl/system | 沿用基准端口 |
| [SRAM_512x128](rtl/system/SRAM_512x128.v) | rtl/system | 沿用基准端口 |
| [TLUL2Axi](rtl/system/TLUL2Axi.v) | rtl/system | hdl/chisel/src/bus/TLUL2Axi.scala |
| [TlulArbiter](rtl/system/TlulArbiter.v) | rtl/system | hdl/chisel/src/bus/TlulArbiter.scala |
| [TlulArbiter_2](rtl/system/TlulArbiter_2.v) | rtl/system | hdl/chisel/src/bus/TlulArbiter.scala |
| [TlulArbiter_3](rtl/system/TlulArbiter_3.v) | rtl/system | hdl/chisel/src/bus/TlulArbiter.scala |
| [TlulLocalXbar](rtl/system/TlulLocalXbar.v) | rtl/system | hdl/chisel/src/bus/TlulLocalXbar.scala |
| [TlulLocalXbar_1](rtl/system/TlulLocalXbar_1.v) | rtl/system | hdl/chisel/src/bus/TlulLocalXbar.scala |
| [TlulRouter](rtl/system/TlulRouter.v) | rtl/system | hdl/chisel/src/bus/TlulRouter.scala |
| [TlulRouter_11](rtl/system/TlulRouter_11.v) | rtl/system | hdl/chisel/src/bus/TlulRouter.scala |
| [TlulRouter_12](rtl/system/TlulRouter_12.v) | rtl/system | hdl/chisel/src/bus/TlulRouter.scala |
| [TlulRouter_13](rtl/system/TlulRouter_13.v) | rtl/system | hdl/chisel/src/bus/TlulRouter.scala |
| [TlulRouter_4](rtl/system/TlulRouter_4.v) | rtl/system | hdl/chisel/src/bus/TlulRouter.scala |
| [TlulRouter_9](rtl/system/TlulRouter_9.v) | rtl/system | hdl/chisel/src/bus/TlulRouter.scala |
