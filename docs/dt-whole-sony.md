# Sony's compiled device tree against ours, whole

Made by scripts/pdx245-dt-whole.py. Do not edit by hand; run the script again.
Sony's side: the base pineapple-v2 with Sony's chip-level overlays and the pdx245 board overlays applied (list in docs/port-against-sony.md); one missing file (pmr735d.dtsi) replaced by a stub.

## 1. Supply rails

- Rails in both trees: 43. Rails only in Sony's: 29. Only in ours: 0.
- Rails in both where something differs: 20.

| Rail | Sony's name | Ours | Sony: limits, start (V) | Ours: limits (V) | Sony: start mode; modes; thresholds (uA) | Ours: start mode; modes; set-load | Always on (Sony / ours) | Differs in |
|---|---|---|---|---|---|---|---|---|
| ldob1 | pm_humu_l1 | vreg_l1b_1p8 | 1.8 to 1.8, 1.8 | 1.8 to 1.8 | high power; low power, high power; 0, 30000 | high power; -; no | no / no | allowed modes |
| ldob14 | pm_humu_l14 | vreg_l14b_3p3 | 3.3 to 3.3, 3.3 | 3.296 to 3.296 | high power; low power, high power; 0, 10000 | high power; low power, high power; yes | no / no | limits; Sony's starting voltage outside our limits |
| ldob2 | pm_humu_l2 | vreg_l2b_3p3 | 3.3 to 3.3, 3.3 | 3.296 to 3.296 | high power; low power, high power; 0, 10000 | high power; -; no | no / no | limits; Sony's starting voltage outside our limits; allowed modes |
| ldob7 | pm_humu_l7 | vreg_l7b_1p8 | 1.8 to 3.008, 1.8 | 1.8 to 3.008 | high power; low power, high power; 0, 10000 | high power; -; no | no / no | allowed modes |
| ldob9 | pm_humu_l9 | vreg_l9b_3p0 | 2.96 to 3.008, 2.96 | 2.96 to 3.008 | high power; low power, high power; 0, 10000 | high power; -; no | no / no | allowed modes |
| ldoc1 | pm_v6c_l1 | vreg_l1c_1p2 | 1.1 to 1.2, 1.2 | 1.2 to 1.2 | high power; low power, high power; 0, 30000 | high power; low power, high power; yes | no / no | limits |
| ldoc3 | pm_v6c_l3 | vreg_l3c_1p2 | 1.2 to 1.2, 1.2 | 1.2 to 1.2 | high power; retention, high power; 0, 30000 | high power; low power, high power; yes | no / no | allowed modes |
| smpc1 | pm_v6c_s1 | vreg_s1c_1p2 | 1.224 to 1.348, 1.256 | 1.256 to 1.348 | retention; retention, high power; 0, 200000 | high power; -; no | no / no | limits; starting mode; allowed modes |
| smpc2 | pm_v6c_s2 | vreg_s2c_0p8 | 0.5 to 1.036, 0.852 | 0.852 to 1.036 | -; -; - | high power; -; no | no / no | limits |
| smpc3 | pm_v6c_s3 | vreg_s3c_0p9 | 0.904 to 1.064, 0.976 | 0.976 to 1.064 | -; -; - | high power; -; no | no / no | limits |
| ldod1 | pm_v6d_l1 | vreg_l1d_0p88 | 0.88 to 0.92, 0.912 | 0.912 to 0.92 | high power; low power, high power; 0, 30000 | high power; low power, high power; yes | no / no | limits |
| ldog2 | pm_v6g_l2 | vreg_l2g_1p7 | 1.7 to 1.7, 1.7 | 1.704 to 1.704 | high power; low power, high power; 0, 30000 | none; -; no | no / no | limits; Sony's starting voltage outside our limits; starting mode; allowed modes |
| ldog3 | pm_v6g_l3 | vreg_l3g_0p91 | 0.88 to 0.912, 0.88 | 0.88 to 0.912 | high power; low power, high power; 0, 30000 | high power; -; no | no / no | allowed modes |
| ldoi1 | pm_v8_l1 | vreg_l1i_0p88 | 0.88 to 0.912, 0.88 | 0.88 to 0.912 | high power; low power, high power; 0, 30000 | high power; -; no | no / no | allowed modes |
| ldoi3 | pm_v8_l3 | vreg_l3i_1p2 | 1.2 to 1.2, 1.2 | 1.2 to 1.2 | high power; low power, high power; 0, 30000 | high power; -; no | no / no | allowed modes |
| smpi4 | pm_v8_s4 | vreg_s4i_0p85 | 0.3 to 1.004, 0.852 | 0.852 to 1.004 | -; -; - | high power; -; no | no / no | limits |
| ldom1 | pm8010m_l1 | vreg_l1m_0p87 | 0.87 to 0.87, 0.87 | 0.872 to 0.872 | high power; low power, high power; 0, 30000 | high power; low power, high power; yes | no / no | limits; Sony's starting voltage outside our limits |
| ldom2 | pm8010m_l2 | vreg_l2m_1p056 | 1.05 to 1.05, 1.05 | 1.056 to 1.056 | high power; low power, high power; 0, 30000 | high power; low power, high power; yes | no / no | limits; Sony's starting voltage outside our limits |
| ldon1 | pm8010n_l1 | vreg_l1n_0p81 | 0.81 to 0.81, 0.81 | 0.816 to 0.816 | high power; low power, high power; 0, 30000 | high power; low power, high power; yes | no / no | limits; Sony's starting voltage outside our limits |
| ldon2 | pm8010n_l2 | vreg_l2n_0p9 | 0.9 to 0.9, 0.9 | 0.904 to 0.904 | high power; low power, high power; 0, 30000 | high power; low power, high power; yes | no / no | limits; Sony's starting voltage outside our limits |

Rails only in Sony's tree (29): cx.lvl (pm_v8_s8_level), ebi.lvl (pm_v6g_s4_level), gfx.lvl (pm_v6d_s5_level), lcx.lvl (pm_v6d_s4_level), ldob10 (pm_humu_l10), ldob11 (pm_humu_l11), ldob4 (pm_humu_l4), ldoc2 (pm_v6c_l2), ldod3 (pm_v6d_l3), ldoe2 (pm_v6e_l2), ldok1 (pmr_nalojr_l1), ldok2 (pmr_nalojr_l2), ldok3 (pmr_nalojr_l3), ldok4 (pmr_nalojr_l4), ldok5 (pmr_nalojr_l5), ldok6 (pmr_nalojr_l6), ldok7 (pmr_nalojr_l7), ldom4 (pm8010m_l4), ldom7 (pm8010m_l7), ldon7 (pm8010n_l7), lmx.lvl (pm_v6d_l2_level), mmcx.lvl (pm_v8_s1_level), mss.lvl (pm_v6g_s5_level), mx.lvl (pm_v8_s3_level), mxc.lvl (pm_v6d_s3_level), nsp.lvl (pm_v8_s6_level), nsp2.lvl (pm_v6g_s1_level), smpg3 (pm_v6g_s3), smpi5 (pm_v8_s5)

Rails only in ours (0): none

## 2. SoC pins our devices set, against Sony's devices in use

- Pins our devices set: 43. Pin states matching one of Sony's: 42. Rows below: 12 (of which 6 have no state from a Sony device in use).

| Pin | State | Ours (device: setting) | Sony's (device: setting) | Differs in |
|---|---|---|---|---|
| 16 | active | wcn7850-pmu: gpio, pull-down, 8 mA | wlan_kiwi: gpio, pull-up, 16 mA, output high | drive strength, output level, pull |
| 17 | active | wcn7850-pmu: gpio, none, 16 mA | - | no state from a Sony device in use |
| 18 | active | wcn7850-pmu: gpio, pull-down, ? mA | - | no state from a Sony device in use |
| 24 | active | serial@898000: qup2_se6, pull-down, 2 mA | qupv3_se14_4uart: gpio, none, 2 mA; qupv3_se14_4uart: qup2_se6_l0, none, 2 mA | pull |
| 27 | active | serial@898000: qup2_se6, pull-up, 2 mA | qupv3_se14_4uart: gpio, pull-down, 2 mA; qupv3_se14_4uart: qup2_se6_l3, none, 2 mA | pull |
| 86 | active | panel@0: mdp_vsync, pull-down, 2 mA | - | no state from a Sony device in use |
| 107 | active | audio-codec: gpio, none, 16 mA, output low | wcd939x_rst_gpio: gpio, pull not stated, 16 mA, output high | output level, pull |
| 133 | active | panel@0: gpio, none, 2 mA | - | no state from a Sony device in use |
| 161 | active | touchscreen@28: gpio, none, 2 mA, output low | - | no state from a Sony device in use |
| 162 | active | touchscreen@28: gpio, none, 2 mA | - | no state from a Sony device in use |
| 182 | active | speaker-amp@30: gpio, none, 2 mA | cs35l45_l: gpio, none, 2 mA; somc_pinctrl: gpio, none, 2 mA | output level |
| 183 | active | speaker-amp@30: gpio, none, 2 mA | cs35l45_l: gpio, none, 2 mA, output low; somc_pinctrl: gpio, none, 2 mA, output low | output level |

Pins set by a Sony device in use and by none of ours: 89.

## 3. Serial buses

- Buses switched on: Sony 9, ours 6; in both 6.

| Address | Kind | Sony (name; speed; devices) | Ours (name; speed; devices) | Note |
|---|---|---|---|---|
| 0x898000 | uart | qupv3_se14_4uart; speed not stated; no device | serial@898000; speed not stated; no device |  |
| 0x89c000 | uart | qupv3_se15_2uart; speed not stated; no device | off or not described | only Sony's |
| 0x984000 | i2c | qupv3_hub_i2c1; 1000000; 0x40 cirrus,cs40l25a | i2c@984000; 1000000; 0x40 cirrus,cs40l25a |  |
| 0x98c000 | i2c | qupv3_hub_i2c3; 1000000; 0x30 cirrus,cs35l45, 0x31 cirrus,cs35l45 | i2c@98c000; 1000000; 0x30 cirrus,cs35l45, 0x31 cirrus,cs35l45 |  |
| 0x990000 | i2c | qupv3_hub_i2c4; 400000; 0x75 dlg,slg51000 | i2c@990000; 400000; 0x75 dlg,slg51000 |  |
| 0xa80000 | i2c | qupv3_se0_i2c; 1000000; 0x28 qcom,sn-nci | i2c@a80000; 1000000; 0x28 nxp,nxp-nci-i2c |  |
| 0xa8c000 | i2c | qupv3_se3_i2c; speed not stated; 0x0e qcom,wcd939x-i2c | off or not described | only Sony's |
| 0xa90000 | i2c | qupv3_se4_i2c; 400000; 0x28 lxs,sw82907 | i2c@a90000; 400000; 0x28 lxs,sw82907 |  |
| 0xa98000 | i2c | qupv3_se6_i2c; speed not stated; 0x64 rtc6226 | off or not described | only Sony's |

## 4. Reserved memory

- Fixed regions: Sony 38, ours 40; same address in both 36.

| Address | Sony (name; size; mapped) | Ours (name; size; mapped) | Note |
|---|---|---|---|
| 0x81c80000 | aop_tme_uefi_merged_mem; 0x74000; no-map | aop-tme-uefi-merged@81c80000; 0x75000; no-map | size differs |
| 0x81cf4000 | chipinfo_mem; 0x1000; no-map | - | only Sony's |
| 0x82800000 | qdss_mem; 0x2000000; mapped | qdss@82800000; 0x2000000; no-map | mapping differs |
| 0xd4e23000 | hwfence_shbuf; 0x2dd000; no-map | - | only Sony's |
| 0xd5100000 | - | splash_region; 0x2b00000; no-map | only ours |
| 0xd7c00000 | - | rmtfs@d7c00000; 0x400000; no-map | only ours |
| 0xe6440000 | - | hwfence-shbuf@e6440000; 0x2dd000; no-map | only ours |
| 0xf3800000 | trust_ui_vm_mem; 0x4400000; mapped | trust-ui-vm@f3800000; 0x4400000; no-map | mapping differs |
| 0xf7c00000 | - | oem-vm@f7c00000; 0x4c00000; no-map | only ours |

Regions placed by the kernel (no fixed address): Sony 14 (cnss_wlan_mem 0x2000000, qseecom_mem 0x1400000, qseecom_ta_mem 0x1000000, qmc_dma_mem 0x1000000, non_secure_display_memory 0xa400000, vm_comm_mem 0x400000, va_md_mem 0x1000000, sp_mem 0x1000000, cdsp_eva_mem 0x400000, adsp_mem_heap 0xc00000, system_cma 0x2800000, cdsp_secure_heap_cma 0x4800000, kinfo_mem 0x1000, dump_mem 0x1800000); ours 0 (none).

## 5. Hardware blocks under /soc that are switched on, by address

- Sony 270, ours 78; same address in both 60; only Sony's 210; only ours 18.

Only ours:

- 0x1c06000 qcom,sm8650-qmp-gen3x2-pcie-phy (phy@1c06000)
- 0x1d88000 qcom,sm8650-inline-crypto-engine (crypto@1d88000)
- 0x1dc4000 qcom,bam-v1.7.0 (dma-controller@1dc4000)
- 0x1dfa000 qcom,sm8650-qce (crypto@1dfa000)
- 0x3d6a000 qcom,adreno-gmu-750.1 (gmu@3d6a000)
- 0x3f40000 qcom,sm8650-ipa (ipa@3f40000)
- 0x6800000 qcom,sm8650-adsp-pas (remoteproc@6800000)
- 0x6aa0000 qcom,sm8650-lpass-wsa-macro (codec@6aa0000)
- 0x6ac0000 qcom,sm8650-lpass-rx-macro (codec@6ac0000)
- 0x6ad0000 qcom,soundwire-v2.0.0 (soundwire@6ad0000)
- 0x6ae0000 qcom,sm8650-lpass-tx-macro (codec@6ae0000)
- 0x6b00000 qcom,sm8650-lpass-wsa-macro (codec@6b00000)
- 0x6d30000 qcom,soundwire-v2.0.0 (soundwire@6d30000)
- 0x6d44000 qcom,sm8650-lpass-va-macro (codec@6d44000)
- 0x6e80000 qcom,sm8650-lpass-lpi-pinctrl (pinctrl@6e80000)
- 0xc400000 qcom,spmi-pmic-arb (spmi@c400000)
- 0xf100000 qcom,sm8650-tlmm (pinctrl@f100000)
- 0x17d90000 qcom,sm8650-epss-l3 (interconnect@17d90000)

Only Sony's:

- 0x0 mmio-sram (mmio_sram)
- 0x139004 qcom,gdsc (gcc_usb30_prim_gdsc)
- 0x150018 qcom,gdsc (gcc_usb3_phy_gdsc)
- 0x15214c syscon (gcc_apcs_gdsc_vote_ctrl)
- 0x152150 syscon (gcc_apcs_gdsc_sleep_ctrl)
- 0x16b004 qcom,gdsc (gcc_pcie_0_gdsc)
- 0x16c000 qcom,gdsc (gcc_pcie_0_phy_gdsc)
- 0x177004 qcom,gdsc (gcc_ufs_phy_gdsc)
- 0x18d004 qcom,gdsc (gcc_pcie_1_gdsc)
- 0x18e000 qcom,gdsc (gcc_pcie_1_phy_gdsc)
- 0x19e000 qcom,gdsc (gcc_ufs_mem_phy_gdsc)
- 0x443000 qcom,ipcc (ipcc_compute_l0)
- 0x800000 qcom,gpi-dma (gpi_dma2)
- 0x188101c qcom,pineapple-spss-pas (spss_pas)
- 0x1d01000 qcom,pcie-crm (pcie_crm)
- 0x1de0000 qcom,qcedev (qcom_cedev)
- 0x3000000 qcom,pineapple-adsp-pas (adsp_pas)
- 0x3d68000 qcom,gen7-gmu (gmu)
- 0x3d99058 syscon (gpu_cc_gx_sw_reset)
- 0x3d9905c qcom,gdsc (gpu_cc_gx_gdsc)
- 0x3d99108 qcom,gdsc (gpu_cc_cx_gdsc)
- 0x3d99168 syscon (gpu_cc_cx_gdsc_hw_ctrl)
- 0x3d99358 syscon (gpu_cc_gx_acd_reset)
- 0x3d99504 syscon (gpu_cc_gx_domain_addr)
- 0x3d9958c syscon (gpu_cc_gx_acd_iroot_reset)
- 0x3e00000 qcom,ipa (ipa_hw)
- 0x6c04000 qcom,bam-v1.7.0 (slimbam)
- 0x6c40000 qcom,slim-ngd-v1.5.0 (slim_msm)
- 0x88e0000 qcom,msm-eud (eud)
- 0xaaf804c qcom,gdsc (video_cc_mvs0c_gdsc)
- 0xaaf8078 qcom,gdsc (video_cc_mvs1c_gdsc)
- 0xaaf80a4 qcom,gdsc (video_cc_mvs0_gdsc)
- 0xaaf80cc qcom,gdsc (video_cc_mvs1_gdsc)
- 0xab00000 qcom,msm-cvp (msm_cvp)
- 0xac01000 qcom,cam-icp_v2_1 (cam_icp)
- 0xac13000 qcom,cam-cpas (qcom,cam-cpas@ac13000)
- 0xac17000 qcom,cci (cam_cci2)
- 0xac25000 qcom,cam-rt-cdm2_1 (qcom,rt-cdm0@ac25000)
- 0xac26000 qcom,cam-rt-cdm2_1 (qcom,rt-cdm1@ac26000)
- 0xac27000 qcom,cam-rt-cdm2_1 (qcom,rt-cdm2@ac27000)
- 0xac28000 qcom,cam-rt-cdm2_1 (qcom,rt-cdm3@ac28000)
- 0xac29000 qcom,cam-rt-cdm2_1 (qcom,rt-cdm4@ac29000)
- 0xac2a000 qcom,cam_jpeg_enc_780 (cam_jpeg_enc0)
- 0xac2b000 qcom,cam_jpeg_dma_780 (cam_jpeg_dma0)
- 0xac2c000 qcom,cam-bps680 (cam_bps)
- 0xac42000 qcom,cam-ipe680 (cam_ipe0)
- 0xac62000 qcom,vfe880 (cam_vfe0)
- 0xac71000 qcom,vfe880 (cam_vfe1)
- 0xac80000 qcom,vfe880 (cam_vfe2)
- 0xac9e000 qcom,sfe880 (cam_sfe0)
- 0xaca6000 qcom,sfe880 (cam_sfe1)
- 0xacae000 qcom,sfe880 (cam_sfe2)
- 0xacb8000 qcom,csid880 (cam_csid0)
- 0xacba000 qcom,csid880 (cam_csid1)
- 0xacbc000 qcom,csid880 (cam_csid2)
- 0xaccb000 qcom,csid-lite880 (cam_csid_lite0)
- 0xacd0000 qcom,csid-lite880 (cam_csid_lite1)
- 0xace4000 qcom,csiphy-v2.2.0 (cam_csiphy0)
- 0xace6000 qcom,csiphy-v2.2.0 (cam_csiphy1)
- 0xace8000 qcom,csiphy-v2.2.0 (cam_csiphy2)
- 0xacea000 qcom,csiphy-v2.2.0 (cam_csiphy3)
- 0xacec000 qcom,csiphy-v2.2.0 (cam_csiphy4)
- 0xacee000 qcom,csiphy-v2.2.0 (cam_csiphy5)
- 0xadd4000 qcom,rpmh-rsc (cam_rsc)
- 0xadd7000 qcom,cam-crm (cam_crm)
- 0xadda000 syscon (camcc_crmc)
- 0xadf0004 qcom,gdsc (cam_cc_bps_gdsc)
- 0xadf0080 qcom,gdsc (cam_cc_ipe_0_gdsc)
- 0xadf00e4 qcom,gdsc (cam_cc_sbi_gdsc)
- 0xadf1004 qcom,gdsc (cam_cc_ife_0_gdsc)
- 0xadf2004 qcom,gdsc (cam_cc_ife_1_gdsc)
- 0xadf2054 qcom,gdsc (cam_cc_ife_2_gdsc)
- 0xadf3058 qcom,gdsc (cam_cc_sfe_0_gdsc)
- 0xadf30a8 qcom,gdsc (cam_cc_sfe_1_gdsc)
- 0xadf30f8 qcom,gdsc (cam_cc_sfe_2_gdsc)
- 0xadf32bc qcom,gdsc (cam_cc_titan_top_gdsc)
- 0xae94000 qcom,dsi-ctrl-hw-v2.8 (mdss_dsi0)
- 0xae95000 qcom,dsi-phy-v5.2 (mdss_dsi_phy0)
- 0xae96000 qcom,dsi-ctrl-hw-v2.8 (mdss_dsi1)
- 0xae97000 qcom,dsi-phy-v5.2 (mdss_dsi_phy1)
- 0xaf09000 qcom,gdsc (disp_cc_mdss_core_gdsc)
- 0xaf0b000 qcom,gdsc (disp_cc_mdss_core_int2_gdsc)
- 0xaf20000 qcom,rpmh-rsc (disp_rsc)
- 0xaf54000 qcom,dp-display (sde_dp)
- 0xb350000 qcom,pineapple-pcie-pdc (pcie_pdc)
- 0xc221000 qcom,mpm2-sleep-counter (qcom,mpm2-sleep-counter@c221000)
- 0xc320000 qcom,sys-pm-violators (sys-pm-vx@c320000)
- 0xc42d000 qcom,spmi-pmic-arb (spmi_bus)
- 0xf000000 qcom,pineapple-pinctrl (tlmm)
- 0x10001000 qcom,coresight-csr (csr)
- 0x10002000 arm,primecell (stm)
- 0x10003000 arm,primecell (tpdm_dcc)
- 0x10004000 arm,primecell (tpda_qdss)
- 0x1000f000 arm,primecell (tpdm_spdm)
- 0x10010000 arm,coresight-cti (qdss_cti)
- 0x10041000 arm,primecell (funnel_in0)
- 0x10046000 arm,primecell (replicator_qdss)
- 0x10048000 arm,primecell (tmc_etr)
- 0x1004e000 arm,primecell (replicator_etr)
- 0x1004f000 arm,primecell (tmc_etr1)
- 0x100ff000 qcom,dcc-v2 (dcc)
- 0x10800000 arm,primecell (tpdm_modem0)
- 0x10802000 arm,coresight-cti (modem_tp_cti)
- 0x10803000 arm,primecell (tpda_modem)
- 0x10804000 arm,primecell (funnel_modem_dl)
- 0x1080b000 arm,coresight-cti (mss_q6_cti)
- 0x1080c000 arm,primecell (funnel_modem_q6)
- 0x1080d000 arm,primecell (funnel_modem_q6_dup)
- 0x1082c000 arm,primecell (tpdm_gcc)
- 0x10831000 arm,coresight-cti (iris_dl_cti)
- 0x10832000 arm,primecell (funnel_video)
- 0x10841000 arm,primecell (tpdm_prng)
- 0x10844000 arm,primecell (tpdm_lpass)
- 0x10845000 arm,coresight-cti (lpass_dl_cti)
- 0x10846000 arm,primecell (funnel_lpass)
- 0x10900000 arm,primecell (tpdm_gfx)
- 0x10902000 arm,primecell (funnel_gfx_dl)
- 0x10940000 arm,primecell (funnel_turing_dup)
- 0x10963000 arm,primecell (funnel_gfx)
- 0x10980000 arm,primecell (tpdm_turing)
- 0x10985000 arm,coresight-cti (turing_dl_cti_0)
- 0x10986000 arm,primecell (tpda_turing)
- 0x10987000 arm,primecell (funnel_turing)
- 0x1098b000 arm,coresight-cti (turing_q6_cti)
- 0x109c0000 arm,primecell (tpdm_dl_south)
- 0x109c1000 arm,primecell (tpda_dl_south)
- 0x109c2000 arm,primecell (funnel_dl_south)
- 0x109d0000 arm,primecell (tpdm_qm)
- 0x10ac0000 arm,primecell (tpdm_trace_noc)
- 0x10ac1000 arm,primecell (trace_noc)
- 0x10b00000 arm,coresight-cti (swao_cti)
- 0x10b06000 arm,primecell (replicator_swao)
- 0x10b08000 arm,primecell (tpda_aoss)
- 0x10b09000 arm,primecell (tpdm_swao_prio0)
- 0x10b0a000 arm,primecell (tpdm_swao_prio1)
- 0x10b0b000 arm,primecell (tpdm_swao_prio2)
- 0x10b0c000 arm,primecell (tpdm_swao_prio3)
- 0x10b0d000 arm,primecell (tpdm_swao)
- 0x10b0e000 arm,primecell (ipcb_tgu)
- 0x10b0f000 arm,primecell (spmi_tgu0)
- 0x10b10000 arm,primecell (spmi_tgu1)
- 0x10b11000 qcom,coresight-csr (swao_csr)
- 0x10b14000 qcom,spmi-pmic-arb-debug (spmi0_debug_bus)
- 0x10c08000 arm,primecell (tpdm_dl_mm)
- 0x10c09000 arm,coresight-cti (dlmm_cti0)
- 0x10c0a000 arm,primecell (funnel_multimedia)
- 0x10c28000 arm,primecell (tpdm_dl_ct)
- 0x10c29000 arm,primecell (tpdm_ipcc)
- 0x10c2a000 arm,coresight-cti (cti0)
- 0x10c2c000 arm,primecell (tpda_dl_center)
- 0x10c2d000 arm,primecell (funnel_dl_center)
- 0x10c38000 arm,primecell (tpdm_rdpm0)
- 0x10c39000 arm,primecell (tpdm_rdpm1)
- 0x10c3a000 arm,primecell (tpdm_rdpm2)
- 0x10c3b000 arm,primecell (tpdm_spare)
- 0x10c3c000 arm,primecell (funnel_dl_west)
- 0x10c60000 arm,primecell (tpdm_mdss)
- 0x10c61000 arm,coresight-cti (mdss_dl_cti)
- 0x10cc0000 arm,primecell (tpdm_tmess1)
- 0x10cc4000 arm,primecell (tpda_tmess)
- 0x10cc5000 arm,primecell (funnel_tmess)
- 0x10d02000 arm,coresight-cti (ddr_dl_0_cti_0)
- 0x10d03000 arm,primecell (funnel_ddr_dl0)
- 0x10d08000 arm,coresight-cti (ddr_dl_1_cti_0)
- 0x10d09000 arm,primecell (tpda_ddr)
- 0x10d0a000 arm,primecell (funnel_ddr_dl1)
- 0x10d20000 arm,primecell (tpdm_ddr_ch02)
- 0x10d21000 arm,coresight-cti (ddr_ch02_dl_cti_0)
- 0x10d22000 arm,primecell (funnel_ddr_ch02)
- 0x10d30000 arm,primecell (tpdm_ddr_ch13)
- 0x10d31000 arm,coresight-cti (ddr_ch13_dl_cti_0)
- 0x10d32000 arm,primecell (funnel_ddr_ch13)
- 0x12010000 arm,coresight-cti (apss_pe0)
- 0x12020000 arm,coresight-cti (apss_pe1)
- 0x12030000 arm,coresight-cti (apss_pe2)
- 0x12040000 arm,coresight-cti (apss_pe3)
- 0x12050000 arm,coresight-cti (apss_pe4)
- 0x12060000 arm,coresight-cti (apss_pe5)
- 0x12070000 arm,coresight-cti (apss_pe6)
- 0x12080000 arm,coresight-cti (apss_pe7)
- 0x12230000 arm,coresight-cti (apss_cluster)
- 0x13860000 arm,primecell (tpdm_apss0)
- 0x13861000 arm,primecell (tpdm_apss1)
- 0x13862000 arm,primecell (tpdm_apss2)
- 0x13863000 arm,coresight-cti (apss_atb_cti)
- 0x13864000 arm,primecell (tpda_apss)
- 0x13880000 arm,primecell (tpdm_llm_gold_apc)
- 0x13890000 arm,primecell (tpdm_apss_apc2)
- 0x138a0000 arm,primecell (tpdm_llm_silver)
- 0x138b0000 arm,primecell (tpdm_llm_gold)
- 0x138c0000 arm,primecell (tpdm_llm_ext)
- 0x138d0000 arm,primecell (tpdm_apss_ubwcp)
- 0x138e0000 arm,coresight-cti (apss_cti0)
- 0x138f0000 arm,coresight-cti (apss_cti1)
- 0x13900000 arm,coresight-cti (apss_cti2)
- 0x14680720 qcom,tz-log (qcom_tzlog)
- 0x17400000 qcom,cpucp (cpucp)
- 0x17425000 qcom,gh-qtmr (qcom,gh-qtimer@17425000)
- 0x17800054 qcom,cpuss-sleep-stats (cpuss-sleep-stats@17800054)
- 0x17891000 qcom,gdsc (apss_ubwcp_pwr_ctrl)
- 0x17980000 qcom,ubwcp (ubwcp)
- 0x179a0000 qcom,qsmmu-v500 (ubwcp_smmu)
- 0x17a80000 syscon (apsscc)
- 0x17d09880 qcom,pmu (qcom_pmu)
- 0x221c2000 qcom,qfprom (qfprom)
- 0x24095000 qcom,llcc-pmu-ver2 (llcc_pmu)
- 0x240b5300 qcom,bwmon4 (bwmon_ubwcp)
- 0x240ba000 syscon (mccc)
- 0xb0000000 qcom,cnss-kiwi (wlan_kiwi)
- 0xd8040000 qcom,cpucp-log (cpucp_log)

## 6. Remote processors

- 0x188101c
  - Sony: qcom,pineapple-spss-pas; firmware not named; memory spss_region_mem 0x9b0a0000+0x1e0000; properties qcom,extra-size, qcom,proxy-clock-names, qcom,qmp, qcom,signal-aop, qcom,spss-scsr-bits
  - ours: off or not described
- 0x3000000
  - Sony: qcom,pineapple-adsp-pas; firmware not named; memory adsp_slpi_mem 0x9df00000+0x4080000; q6_adsp_dtb_mem 0x9de80000+0x80000; properties qcom,qmp, qcom,signal-aop
  - ours: off or not described
- 0x4080000
  - Sony: qcom,pineapple-modem-pas; firmware not named; memory mpss_mem 0x8bc00000+0xf400000; q6_mpss_dtb_mem 0x9b000000+0x80000; system_cma; properties qcom,qmp, qcom,signal-aop
  - ours: qcom,sm8650-mpss-pas; firmware qcom/sm8650/sony/asahi/modem.mbn, qcom/sm8650/sony/asahi/modem_dtb.mbn; memory mpss@8bc00000 0x8bc00000+0xf400000; q6-mpss-dtb@9b000000 0x9b000000+0x80000; mpss-dsm@86b00000 0x86b00000+0x4900000; mpss-dsm-2@8b400000 0x8b400000+0x800000; qlink-logging@84800000 0x84800000+0x200000; properties qcom,qmp
- 0x6800000
  - Sony: off or not described
  - ours: qcom,sm8650-adsp-pas; firmware qcom/sm8650/sony/asahi/adsp.mbn, qcom/sm8650/sony/asahi/adsp_dtb.mbn; memory adspslpi@9df00000 0x9df00000+0x4080000; q6-adsp-dtb@9de80000 0x9de80000+0x80000; properties qcom,qmp
- 0x32300000
  - Sony: qcom,pineapple-cdsp-pas; firmware not named; memory cdsp_mem 0x9ca00000+0x1400000; q6_cdsp_dtb_mem 0x9de00000+0x80000; properties qcom,qmp, qcom,signal-aop
  - ours: qcom,sm8650-cdsp-pas; firmware qcom/sm8650/sony/asahi/cdsp.mbn, qcom/sm8650/sony/asahi/cdsp_dtb.mbn; memory cdsp@9ca00000 0x9ca00000+0x1400000; q6-cdsp-dtb@9de00000 0x9de00000+0x80000; global-sync@82600000 0x82600000+0x100000; properties qcom,qmp

## 7. Rails switched by a pin (fixed regulators)

- Switched by the same pin in both trees: 1. Only in Sony's: 3. Only in ours: 0. Fixed rails with no pin: Sony 1, ours 1.

| Pin | Sony's | Ours | Differs in |
|---|---|---|---|
| PMIC bus ID 8 8 | cam_pmic0_vin7_supply; - V; on when high; start 5000 us, off-on 5000 us; input -; users: dialog_pmic_0 (vin7) | cam_pmic_vin7; - V; on when high; start 5000 us, off-on 5000 us; input -; users: pmic@75 (vin7) | - |

Only in Sony's (3):

- PMIC bus ID 3 4: cam_pmic0_cs; - V; on when high; start 0 us, off-on 0 us; input -; users: dialog_pmic_0 (cs), sony_camera_module_0 (cam_pmic_cs0), sony_camera_module_1 (cam_pmic_cs0), sony_camera_module_2 (cam_pmic_cs0), sony_camera_module_3 (cam_pmic_cs0)
- SoC 81: camera0_vana_vreg; - V; on when high; start 0 us, off-on 0 us; input -; users: sony_camera_module_0 (cam_vana2)
- SoC 82: camera1_vana_vreg; - V; on when high; start 0 us, off-on 0 us; input -; users: sony_camera_module_1 (cam_vana2)

Only in ours (0):


## 8. PMIC pins set by devices

- PMIC pins our devices set: 7. Matching a state of Sony's in everything both state: 6. Rows below: 4 (differences, pins Sony sets nowhere, and matches where Sony leaves a setting unstated).

| PMIC bus ID, pin | State | Ours (device: setting) | Sony's (device: setting) | Differs in |
|---|---|---|---|---|
| 1, gpio12 | active | mmc@8804000: function normal, source 1, out input, bias pull-down | sdhc_2: function normal, source 2, out input, bias pull-down | source |
| 1, gpio12 | sleep | mmc@8804000: function normal, source 1, out input, bias pull-down | sdhc_2: function normal, source 2, out input, bias pull-down | source |
| 3, gpio4 | active | pmic@75: function normal, source 1, strength low, out low, type push-pull | somc_pinctrl_pmic: source 1, strength low, out low, type push-pull | nothing (Sony states no function) |
| 8, gpio8 | active | cam-pmic-vin7-regulator: function normal, source 1, strength low, out low, type push-pull | somc_pinctrl_pmic: source 1, strength low, out low, type push-pull | nothing (Sony states no function) |

PMIC pins set by a Sony device in use and by none of ours (28):

- 0, gpio1: somc_pinctrl_pmic (active): function normal, source 1, bias high impedance
- 0, gpio2: somc_pinctrl_pmic (active): function normal, source 1, bias high impedance
- 0, gpio5: somc_pinctrl_pmic (active): function normal, source 1, bias high impedance
- 1, gpio1: somc_pinctrl_pmic (active): function normal, bias high impedance
- 1, gpio11: somc_pinctrl_pmic (active): function normal, bias high impedance
- 1, gpio2: somc_pinctrl_pmic (active): function normal, bias high impedance
- 1, gpio3: somc_pinctrl_pmic (active): function normal, source 0, bias high impedance
- 1, gpio9: egistec_fp (active): function normal, source 1, strength low, out high, type push-pull; egistec_fp (active): function normal, source 1, strength low, out low, type push-pull; somc_pinctrl_pmic (active): function normal, source 1, strength low, out low, type push-pull
- 2, gpio4: somc_pinctrl_pmic (active): function normal, bias high impedance
- 2, gpio5: somc_pinctrl_pmic (active): function normal, bias high impedance
- 2, gpio6: somc_pinctrl_pmic (active): function normal, bias high impedance
- 4, gpio4: somc_pinctrl_pmic (active): function normal, bias high impedance
- 4, gpio5: somc_pinctrl_pmic (active): function normal, bias high impedance
- 4, gpio6: somc_pinctrl_pmic (active): function normal, bias high impedance
- 6, gpio6: somc_pinctrl_pmic (active): function normal, bias high impedance
- 7, gpio1: somc_pinctrl_pmic (active): function normal, bias high impedance
- 7, gpio10: somc_pinctrl_pmic (active): function normal, source 0, bias high impedance
- 7, gpio12: somc_pinctrl_pmic (active): function normal, bias high impedance
- 7, gpio2: somc_pinctrl_pmic (active): function normal, bias high impedance
- 7, gpio3: somc_pinctrl_pmic (active): function normal, bias high impedance
- 7, gpio4: somc_pinctrl_pmic (active): function normal, bias high impedance
- 7, gpio5: somc_pinctrl_pmic (active): function normal, source 1, bias high impedance
- 7, gpio6: somc_pinctrl_pmic (active): function normal, source 1, bias high impedance
- 7, gpio9: somc_pinctrl_pmic (active): function normal, bias high impedance
- 8, gpio4: somc_pinctrl_pmic (active): function normal, bias high impedance
- 8, gpio5: somc_pinctrl_pmic (active): function normal, bias high impedance
- 8, gpio6: somc_pinctrl_pmic (active): function normal, bias high impedance
- 8, gpio7: somc_pinctrl_pmic (active): function normal, bias high impedance

## 9. Who uses each power-manager rail that both trees describe

- Rails in both: 43. With users in Sony's tree and none in ours: 13. Names of devices differ between the trees, so read the two columns side by side.

| Rail | Sony's users | Our users |
|---|---|---|
| bobb1 | egistec_fp (vcc_fp), wcd939x_codec (cdc-vdd-mic-bias) | audio-codec (vdd-mic-bias), regulators-0 (vdd-l2-l13-l14), regulators-0 (vdd-l5-l16), regulators-0 (vdd-l6-l7), regulators-0 (vdd-l8-l9), regulators-6 (vdd-l6) |
| bobb2 | none | regulators-0 (vdd-l17), regulators-6 (vdd-l3-l4), regulators-7 (vdd-l5), regulators-7 (vdd-l6) |
| ldob1 | sony_camera_module_0 (cam_gyro) | l1b-test (default) |
| ldob12 | none | panel@0 (vddio) |
| ldob13 | none | panel@0 (vci) |
| ldob14 | none | none |
| ldob15 | bluetooth (qcom,bt-vdd18-aon), fm_rtc6226 (vio), pm8550b_eusb2_repeater (vdd18), wcd939x_codec (cdc-vdd-buck), wcd939x_codec (cdc-vdd-px), wcd939x_codec (cdc-vdd-rx), wcd939x_codec (cdc-vdd-tx), wcd_usbss (vdd-usb-cp), wlan_kiwi (vdd-wlan-io) | audio-codec (vdd-buck), audio-codec (vdd-io), audio-codec (vdd-px), audio-codec (vdd-rxtx), phy@fd00 (vdd18), wcn7850-pmu (vddio) |
| ldob16 | fm_rtc6226 (vdd) | none |
| ldob17 | ufshc_mem (vcc) | ufshc@1d84000 (vcc) |
| ldob2 | none | none |
| ldob5 | pm8550b_eusb2_repeater (vdd3) | phy@fd00 (vdd3) |
| ldob6 | none | none |
| ldob7 | none | none |
| ldob8 | sdhc_2 (vdd-io) | mmc@8804000 (vqmmc) |
| ldob9 | sdhc_2 (vdd) | mmc@8804000 (vmmc) |
| ldoc1 | ufshc_mem (vccq) | ufshc@1d84000 (vccq) |
| ldoc3 | bluetooth (qcom,bt-vdd12-io), ufshc_mem (qcom,vddp-ref-clk), wlan_kiwi (vdd-wlan-io12) | wcn7850-pmu (vddio1p2) |
| ldod1 | ufsphy_mem (vdda-phy) | phy@1d80000 (vdda-phy) |
| ldoe3 | none | none |
| ldog1 | none | none |
| ldog2 | none | l2g-test (default) |
| ldog3 | sde_dp (vdda-0p9), usb_qmp_dp_phy (vdd) | phy@88e8000 (vdda-phy) |
| ldoi1 | eusb2_phy0 (vdd), mdss_dsi_phy0 (vdda-0p9), mdss_dsi_phy1 (vdda-0p9), qcom,limits-dcvs (isens_vref_0p8), rpmh-regulator-ldoi1 (proxy), sde_dp (vdda_usb-0p9), ufsphy_mem (vdda-qref) | phy@1c06000 (vdda-phy), phy@88e3000 (vdd), phy@ae95000 (vdds) |
| ldoi2 | cam_csiphy0 (csi-vdd-0p9), cam_csiphy1 (csi-vdd-0p9), cam_csiphy2 (csi-vdd-0p9), cam_csiphy3 (csi-vdd-0p9), cam_csiphy4 (csi-vdd-0p9), cam_csiphy5 (csi-vdd-0p9) | none |
| ldoi3 | cam_csiphy0 (csi-vdd-1p2), cam_csiphy1 (csi-vdd-1p2), cam_csiphy2 (csi-vdd-1p2), cam_csiphy3 (csi-vdd-1p2), cam_csiphy4 (csi-vdd-1p2), cam_csiphy5 (csi-vdd-1p2), eusb2_phy0 (vdda12), mdss_dsi0 (vdda-1p2), mdss_dsi1 (vdda-1p2), qcom,limits-dcvs (isens_vref_1p8), rpmh-regulator-ldoi3 (proxy), sde_dp (vdda-1p2), ufsphy_mem (vdda-pll), usb_qmp_dp_phy (core) | dsi@ae94000 (vdda), phy@1c06000 (vdda-pll), phy@1d80000 (vdda-pll), phy@88e3000 (vdda12), phy@88e8000 (vdda-pll) |
| ldom1 | sony_camera_module_0 (cam_vdig) | none |
| ldom2 | sony_camera_module_2 (cam_vdig) | none |
| ldom3 | sony_camera_module_2 (cam_vana) | none |
| ldom5 | sony_camera_module_3 (cam_vana2) | none |
| ldom6 | sony_camera_module_3 (cam_vana) | none |
| ldon1 | sony_camera_module_1 (cam_vdig) | none |
| ldon2 | sony_camera_module_1 (cam_vdig2) | none |
| ldon3 | sony_camera_module_1 (cam_vaf) | none |
| ldon4 | sony_camera_module_1 (cam_vaf2) | none |
| ldon5 | sony_camera_module_1 (cam_ois2) | none |
| ldon6 | sony_camera_module_1 (cam_ois) | none |
| smpc1 | bluetooth (qcom,bt-vdd-rfa1), ufshc_mem (qcom,vccq-parent), wlan_kiwi (vdd-wlan-rfa2) | regulators-0 (vdd-l11), regulators-0 (vdd-l3), regulators-1 (vdd-l1), regulators-1 (vdd-l2), regulators-1 (vdd-l3), regulators-5 (vdd-l3), regulators-6 (vdd-l1-l2), regulators-7 (vdd-l1-l2), wcn7850-pmu (vddrfa1p2) |
| smpc2 | wlan_kiwi (vdd-wlan-aon) | wcn7850-pmu (vddaon) |
| smpc3 | bluetooth (qcom,bt-vdd-aon), bluetooth (qcom,bt-vdd-dig), bluetooth (qcom,bt-vdd-rfaOp8), wlan_kiwi (vdd-wlan-dig) | regulators-2 (vdd-l1), regulators-3 (vdd-l3), regulators-4 (vdd-l1), regulators-4 (vdd-l3), regulators-5 (vdd-l1), regulators-5 (vdd-l2), wcn7850-pmu (vdddig) |
| smpc4 | none | none |
| smpc5 | none | none |
| smpc6 | bluetooth (qcom,bt-vdd-rfa2), wlan_kiwi (vdd-wlan-rfa1) | regulators-0 (vdd-l12), regulators-0 (vdd-l15), regulators-6 (vdd-l5), wcn7850-pmu (vddrfa1p8) |
| smpi4 | wlan_kiwi (vdd-wlan) | wcn7850-pmu (vdd) |

