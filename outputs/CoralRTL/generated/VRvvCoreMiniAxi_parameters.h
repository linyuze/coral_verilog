#ifndef CORALNPU_PARAMETERS_H_
#define CORALNPU_PARAMETERS_H_

#include <stdbool.h>

#define KP_hartId  0
#define KP_xlen  32
#define KP_instructionBits  32
#define KP_instructionLanes  4
#define KP_enableVerification  false
#define KP_rawExposeDebugPorts  false
#define KP_enableRvv  true
#define KP_rvvVlen  128
#define KP_enableVme  false
#define KP_vmeTeRatio  8
#define KP_vmeSubtileBytes  16
#define KP_vmeMaxTileWrites  4
#define KP_enableFloat  true
#define KP_enableZfbfmin  true
#define KP_enableVectorBf16  true
#define KP_enableDma  false
#define KP_fpuPipeRegs  4
#define KP_floatPulpDivsqrt  0
#define KP_scalarRegCount  32
#define KP_scalarRegCountWidth  5
#define KP_floatRegCount  32
#define KP_floatRegfileBaseAddr  32
#define KP_floatRegCountWidth  5
#define KP_rvvRegfileBaseAddr  64
#define KP_rvvRegCount  32
#define KP_rvvRegCountWidth  5
#define KP_vmeRegCount  16
#define KP_vmeRegCountWidth  4
#define KP_retirementBufferSize  16
#define KP_retirementLanes  8
#define KP_enableAxiInstructionFetch  false
#define KP_fetchDataBits  128
#define KP_lsuDataBits  128
#define KP_lsuStrictWindowBytes  32
#define KP_lsuSlotTxidEntries  8
#define KP_itcmSizeKBytes  8
#define KP_dtcmSizeKBytes  32
#define KP_itcmNumBanks  1
#define KP_dtcmNumBanks  2
#define KP_axi2IdBits  6
#define KP_csrInCount  13
#define KP_csrOutCount  9
#define KP_tlul2AxiMaxReadTx  8
#define KP_tlul2AxiMaxWriteTx  8
#define KP_programCounterBits 32
#define KP_fetchAddrBits 32
#define KP_lsuAddrBits 32
#define KP_axi2AddrBits 32
#define KP_dbusSize 5
#define KP_useRetirementBuffer false
#define KP_retirementBufferIdxWidth 7
#define KP_exposeDebugPorts false
#endif
