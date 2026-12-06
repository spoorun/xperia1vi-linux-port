# Sony's device tree against ours: pin pulls and supply voltages

Made by scripts/pdx245-dt-compare.py from Sony's sources (the files given with --sony) and our compiled tree. Do not edit by hand; run the script again.

## How to read it

- Pull: none (bias-disable), pull-up (weak, the chip's ordinary one), strong pull-up (2.2 kOhm, for I2C), pull-down, keeper, or not stated.
- Sony column: 'used by X' is a state a device applies; 'set at start' is Sony's start-up list (somc_pinctrl), which sets every listed pin once; 'node not used by anything' is a node that exists but nothing applies. Where Sony's file says 'Follow QC' the states of Qualcomm's own files are listed; a pin can have several, for uses this phone may not have.
- Ours: the states our devices apply. A pin we do not describe keeps what the bootloader left; only a live reading shows that.
- Rails: the lowest and highest voltage each tree allows. This is not what each device asks for at run time, which the comparison does not cover.
- Not covered: drive strength, pin function, sleep states of pins we do not describe, and what Sony's drivers set outside the device tree.

## Summary

- SoC pins: 207 listed. Of those our tree describes through a device in use, 25 have the same pull as Sony's and 13 differ; 167 are not described by us at all (they keep whatever the bootloader set).
- Supply rails: 71 listed; 12 have voltage limits that are not identical to Sony's, of which 5 lie outside Sony's limits.

### Pins we describe whose pull differs

| GPIO | Sony's name | Sony | Ours (K15) | Verdict |
|---|---|---|---|---|
| 16 | HMT_WLAN_EN | Qualcomm's files: strong pull-up (qupv3_se12_i2c_sda_active); none (qupv3_se12_spi_miso_active); pull-up (cnss_wlan_en_active) | pull-down | not among the states of Qualcomm's files; check by hand |
| 18 | HMT_SW_CTRL | Qualcomm's files: none (qupv3_se12_spi_clk_active) | pull-down | not among the states of Qualcomm's files; check by hand |
| 24 | HMT_BT_UART_CTS | Qualcomm's files: none (qupv3_se14_default_cts); none (qupv3_se14_cts) | pull-down | not among the states of Qualcomm's files; check by hand |
| 27 | HMT_BT_UART_RX | Qualcomm's files: pull-down (qupv3_se14_default_rx); none (qupv3_se14_rx) | pull-up | not among the states of Qualcomm's files; check by hand |
| 48 | TS_I2C_SDA | none (qup1_se4_l0, 2 mA), used by qupv3_se4_i2c | pull-up | DIFFERS; same with K15a |
| 49 | TS_I2C_SCL | none (qup1_se4_l1, 2 mA), used by qupv3_se4_i2c | pull-up | DIFFERS; same with K15a |
| 66 | HAP_I2C_SDA | none (i2chub0_se1_l0, 2 mA), used by qupv3_hub_i2c1 | pull-up | DIFFERS; same with K15a |
| 67 | HAP_I2C_SCL | none (i2chub0_se1_l1, 2 mA), used by qupv3_hub_i2c1 | pull-up | DIFFERS; same with K15a |
| 70 | SPK_AMP_I2C_SDA | none (i2chub0_se3_l0, 2 mA), used by qupv3_hub_i2c3 | pull-up | DIFFERS; same with K15a |
| 71 | SPK_AMP_I2C_SCL | none (i2chub0_se3_l1, 2 mA), used by qupv3_hub_i2c3 | pull-up | DIFFERS; same with K15a |
| 72 | APPS_I2C_0_SDA | strong pull-up (i2chub0_se4_l0, 2 mA), used by qupv3_hub_i2c4; asleep: pull-up | pull-up | DIFFERS; same with K15a |
| 73 | APPS_I2C_0_SCL | strong pull-up (i2chub0_se4_l1, 2 mA), used by qupv3_hub_i2c4; asleep: pull-up | pull-up | DIFFERS; same with K15a |
| 107 | WCD_RESET_N | Qualcomm's files: not stated (wcd939x_reset_active) | none | not among the states of Qualcomm's files; check by hand |

### Rails whose voltage limits differ

| Rail | Sony's name | Sony (V) | Our name | Ours (V) | Used in our tree by | Verdict |
|---|---|---|---|---|---|---|
| ldoc1 | pm_v6c_l1 | 1.1 to 1.2 (starts at 1.2) | vreg_l1c_1p2 | 1.2 | ufshc@1d84000 | ours narrower, inside Sony's limits |
| smpc1 | pm_v6c_s1 | 1.224 to 1.348 (starts at 1.256) | vreg_s1c_1p2 | 1.256 to 1.348 | regulators-0, regulators-1, regulators-5 … | ours narrower, inside Sony's limits |
| smpc2 | pm_v6c_s2 | 0.5 to 1.036 (starts at 0.852) | vreg_s2c_0p8 | 0.852 to 1.036 | wcn7850-pmu | ours narrower, inside Sony's limits |
| smpc3 | pm_v6c_s3 | 0.904 to 1.064 (starts at 0.976) | vreg_s3c_0p9 | 0.976 to 1.064 | regulators-2, regulators-3, regulators-4 … | ours narrower, inside Sony's limits |
| ldog2 | pm_v6g_l2 | 1.7 [phone's file] | vreg_l2g_1p7 | 1.704 | l2g-test | within one 8 mV step of Sony's |
| smpi4 | pm_v8_s4 | 0.3 to 1.004 (starts at 0.852) | vreg_s4i_0p85 | 0.852 to 1.004 | wcn7850-pmu | ours narrower, inside Sony's limits |
| ldom1 | pm8010m_l1 | 0.87 [phone's file] | vreg_l1m_1p1 | 1.104 | no user in our tree | OUTSIDE Sony's limits |
| ldom2 | pm8010m_l2 | 1.05 [phone's file] | vreg_l2m_1p056 | 1.056 | no user in our tree | within one 8 mV step of Sony's |
| ldon1 | pm8010n_l1 | 0.81 [phone's file] | vreg_l1n_1p1 | 1.104 | no user in our tree | OUTSIDE Sony's limits |
| ldon2 | pm8010n_l2 | 0.9 [phone's file] | vreg_l2n_1p056 | 1.056 | no user in our tree | OUTSIDE Sony's limits |
| ldon3 | pm8010n_l3 | 2.8 [phone's file] | vreg_l3n_1p8 | 1.8 | no user in our tree | OUTSIDE Sony's limits |
| ldon4 | pm8010n_l4 | 2.8 [phone's file] | vreg_l4n_1p8 | 1.8 | no user in our tree | OUTSIDE Sony's limits |

## (a) Pull on every SoC pin

| GPIO | Sony's name | Sony | Ours (K15) | K15a drafts | Live on the phone | Verdict |
|---|---|---|---|---|---|---|
| 0 | SW_SERVICE | pull-up (gpio, 2 mA, input-enable), set at start; Qualcomm's files: pull-up (qupv3_se8_i2c_sda_active); none (qupv3_se8_spi_miso_active); pull-up (qupv3_se8_i3c_sda_active) … | not described | as K15 |  | — |
| 1 | CAM2_RESET_N | none (gpio, 2 mA, output-low), used by sony,camera_modules@2 | not described | as K15 |  | — |
| 2 | CAM0_RESET_N | none (gpio, 2 mA, output-low), used by sony,camera_modules@1 | not described | as K15 |  | — |
| 3 | NC | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: none (qupv3_se8_spi_cs_active) | not described | as K15 |  | — |
| 4 | NC | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: pull-up (qupv3_se9_i2c_sda_active); none (qupv3_se9_spi_miso_active) | not described | as K15 |  | — |
| 5 | NC | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: pull-up (qupv3_se9_i2c_scl_active); none (qupv3_se9_spi_mosi_active) | not described | as K15 |  | — |
| 6 | NC | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: none (qupv3_se9_spi_clk_active) | not described | as K15 |  | — |
| 7 | NC | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: none (qupv3_se9_spi_cs_active) | not described | as K15 |  | — |
| 8 | NC | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: pull-up (qupv3_se10_i2c_sda_active); none (qupv3_se10_spi_miso_active); pull-up (qupv3_se10_i3c_sda_active) … | not described | as K15 |  | — |
| 9 | NC | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: pull-up (qupv3_se10_i2c_scl_active); none (qupv3_se10_spi_mosi_active); pull-up (qupv3_se10_i3c_scl_active) … | not described | as K15 |  | — |
| 10 | NC | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: none (qupv3_se10_spi_clk_active) | not described | as K15 |  | — |
| 11 | NC | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: none (qupv3_se10_spi_cs_active) | not described | as K15 |  | — |
| 12 | CCI_I2C3_SDA | none (cci_i2c_sda3, 2 mA), set at start; Qualcomm's files: pull-up (qupv3_se11_i2c_sda_active); none (qupv3_se11_spi_miso_active); pull-up (qupv3_se11_i3c_sda_active) … | none (cci1-1-default-state, cci@ac16000) | as K15 |  | same as one of Qualcomm's states |
| 13 | CCI_I2C3_SCL | none (cci_i2c_scl3, 2 mA), set at start; Qualcomm's files: pull-up (qupv3_se11_i2c_scl_active); none (qupv3_se11_spi_mosi_active); pull-up (qupv3_se11_i3c_scl_active) … | none (cci1-1-default-state, cci@ac16000) | as K15 |  | same as one of Qualcomm's states |
| 14 | NC | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: none (qupv3_se11_spi_clk_active) | not described | as K15 |  | — |
| 15 | CAM1_RESET_N | none (gpio, 2 mA, output-low), used by sony,camera_modules@0 | not described | as K15 |  | — |
| 16 | HMT_WLAN_EN | Qualcomm's files: strong pull-up (qupv3_se12_i2c_sda_active); none (qupv3_se12_spi_miso_active); pull-up (cnss_wlan_en_active) | pull-down (wlan-en-state, wcn7850-pmu) | as K15 |  | not among the states of Qualcomm's files; check by hand |
| 17 | HMT_BT_EN | Qualcomm's files: strong pull-up (qupv3_se12_i2c_scl_active); none (qupv3_se12_spi_mosi_active) | none (bt-default-state, wcn7850-pmu) | as K15 |  | same as one of Qualcomm's states |
| 18 | HMT_SW_CTRL | Qualcomm's files: none (qupv3_se12_spi_clk_active) | pull-down (bt-default-state, wcn7850-pmu) | as K15 |  | not among the states of Qualcomm's files; check by hand |
| 19 | HMT_SW_CTRL_WL_CX | Qualcomm's files: none (qupv3_se12_spi_cs_active) | not described | as K15 |  | — |
| 20 | NC | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: strong pull-up (qupv3_se13_i2c_sda_active); none (qupv3_se13_spi_miso_active); none (qupv3_se13_q2spi_miso_active) | not described | as K15 |  | — |
| 21 | NC | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: strong pull-up (qupv3_se13_i2c_scl_active); none (qupv3_se13_spi_mosi_active); pull-down (qupv3_se13_q2spi_mosi_active) | not described | as K15 |  | — |
| 22 | NC | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: none (qupv3_se13_spi_clk_active); pull-down (qupv3_se13_q2spi_clk_active) | not described | as K15 |  | — |
| 23 | NC | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: none (qupv3_se13_spi_cs_active); pull-down (qupv3_se13_q2spi_doorbell_active) | not described | as K15 |  | — |
| 24 | HMT_BT_UART_CTS | Qualcomm's files: none (qupv3_se14_default_cts); none (qupv3_se14_cts) | pull-down (qup-uart14-cts-rts-state, serial@898000) | as K15 |  | not among the states of Qualcomm's files; check by hand |
| 25 | HMT_BT_UART_RFR | Qualcomm's files: pull-down (qupv3_se14_default_rts); pull-down (qupv3_se14_rts) | pull-down (qup-uart14-cts-rts-state, serial@898000) | as K15 |  | same as one of Qualcomm's states |
| 26 | HMT_BT_UART_TX | Qualcomm's files: pull-up (qupv3_se14_default_tx); pull-up (qupv3_se14_tx) | pull-up (qup-uart14-default-state, serial@898000) | as K15 |  | same as one of Qualcomm's states |
| 27 | HMT_BT_UART_RX | Qualcomm's files: pull-down (qupv3_se14_default_rx); none (qupv3_se14_rx) | pull-up (qup-uart14-default-state, serial@898000) | as K15 |  | not among the states of Qualcomm's files; check by hand |
| 28 | NC | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 |  | — |
| 29 | USB_CC_DIR | Qualcomm's files: pull-down (usb3phy_portselect_default); pull-down (usb3phy_portselect_gpio) | not described | as K15 |  | — |
| 30 | DEBUG_UART_TX | Qualcomm's files: none (qupv3_se15_2uart_tx_active) | not described | as K15 |  | — |
| 31 | DEBUG_UART_RX | Qualcomm's files: none (qupv3_se15_2uart_rx_active) | not described | as K15 |  | — |
| 32 | NFC_I2C_SDA | Qualcomm's files: pull-up (qupv3_se0_i2c_sda_active); pull-up (qupv3_se0_i3c_sda_active); none (qupv3_se0_i3c_disable) … | pull-up (qup-i2c0-data-clk-state, i2c@a80000) | as K15 |  | same as one of Qualcomm's states |
| 33 | NFC_I2C_SCL | Qualcomm's files: pull-up (qupv3_se0_i2c_scl_active); pull-up (qupv3_se0_i3c_scl_active); none (qupv3_se0_i3c_disable) … | pull-up (qup-i2c0-data-clk-state, i2c@a80000) | as K15 |  | same as one of Qualcomm's states |
| 34 | NFC_EN | Qualcomm's files: none (qupv3_se0_spi_clk_active); none (nfc_enable_active) | none (nfc-en-default-state, nfc@28) | as K15 |  | same as one of Qualcomm's states |
| 35 | NFC_CLK_REQ | Qualcomm's files: none (qupv3_se0_spi_cs_active); none (nfc_enable_active) | none (nfc-en-default-state, nfc@28) | as K15 |  | same as one of Qualcomm's states |
| 36 |  | Qualcomm's files: pull-up (qupv3_se1_i2c_sda_active); none (qupv3_se1_spi_miso_active) | reserved: not touched | as K15 |  | — |
| 37 |  | Qualcomm's files: pull-up (qupv3_se1_i2c_scl_active); none (qupv3_se1_spi_mosi_active) | reserved: not touched | as K15 |  | — |
| 38 |  | Qualcomm's files: none (qupv3_se1_spi_clk_active) | reserved: not touched | as K15 |  | — |
| 39 |  | Qualcomm's files: none (qupv3_se1_spi_cs_active) | reserved: not touched | as K15 |  | — |
| 40 | FP_SPI_MISO | Qualcomm's files: strong pull-up (qupv3_se2_i2c_sda_active); none (qupv3_se2_spi_miso_active) | not described | as K15 |  | — |
| 41 | FP_SPI_MOSI | Qualcomm's files: strong pull-up (qupv3_se2_i2c_scl_active); none (qupv3_se2_spi_mosi_active) | not described | as K15 |  | — |
| 42 | FP_SPI_CLK | Qualcomm's files: none (qupv3_se2_spi_clk_active) | not described | as K15 |  | — |
| 43 | FP_SPI_CS_N | Qualcomm's files: none (qupv3_se2_spi_cs_active) | not described | as K15 |  | — |
| 44 | APPS_1P2_I2C_SDA | Qualcomm's files: strong pull-up (qupv3_se3_i2c_sda_active); none (qupv3_se3_spi_miso_active) | not described | as K15 |  | — |
| 45 | APPS_1P2_I2C_SCL | Qualcomm's files: strong pull-up (qupv3_se3_i2c_scl_active); none (qupv3_se3_spi_mosi_active) | not described | as K15 |  | — |
| 46 | NC | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: none (qupv3_se3_spi_clk_active) | not described | as K15 |  | — |
| 47 | TRAY_DET | Qualcomm's files: none (qupv3_se3_spi_cs_active) | not described | as K15 |  | — |
| 48 | TS_I2C_SDA | none (qup1_se4_l0, 2 mA), used by qupv3_se4_i2c | pull-up (qup-i2c4-data-clk-state, i2c@a90000) | none |  | DIFFERS; same with K15a |
| 49 | TS_I2C_SCL | none (qup1_se4_l1, 2 mA), used by qupv3_se4_i2c | pull-up (qup-i2c4-data-clk-state, i2c@a90000) | none |  | DIFFERS; same with K15a |
| 50 | NC | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: pull-down (qupv3_se4_spi_clk_active) | not described | as K15 |  | — |
| 51 | NC | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: pull-down (qupv3_se4_spi_cs_active) | not described | as K15 |  | — |
| 52 | NC | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: strong pull-up (qupv3_se5_i2c_sda_active); none (qupv3_se5_spi_miso_active) | not described | as K15 |  | — |
| 53 | DISP_ERR_FG | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: strong pull-up (qupv3_se5_i2c_scl_active); none (qupv3_se5_spi_mosi_active) | not described | as K15 |  | — |
| 54 | NC | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: none (qupv3_se5_spi_clk_active) | not described | as K15 |  | — |
| 55 | NC | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: none (qupv3_se5_spi_cs_active) | not described | as K15 |  | — |
| 56 | WLC_I2C_SDA | none (qup1_se6_l0, 2 mA), node not used by anything; Qualcomm's files: pull-up (qupv3_se6_i2c_sda_active); none (qupv3_se6_spi_miso_active) | not described | as K15 |  | — |
| 57 | WLC_I2C_SCL | none (qup1_se6_l1, 2 mA), node not used by anything; Qualcomm's files: pull-up (qupv3_se6_i2c_scl_active); none (qupv3_se6_spi_mosi_active) | not described | as K15 |  | — |
| 58 | RF_ID_EXTENSION_1 | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: none (qupv3_se6_spi_clk_active) | not described | as K15 |  | — |
| 59 | RF_ID_EXTENSION_2 | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: none (qupv3_se6_spi_cs_active) | not described | as K15 |  | — |
| 60 | NFC_ESE_SPI_MISO_1P8 | Qualcomm's files: strong pull-up (qupv3_se7_i2c_sda_active); pull-down (qupv3_se7_spi_miso_active) | reserved: not touched | as K15 |  | — |
| 61 | NFC_ESE_SPI_MOSI_1P8 | Qualcomm's files: strong pull-up (qupv3_se7_i2c_scl_active); pull-down (qupv3_se7_spi_mosi_active) | reserved: not touched | as K15 |  | — |
| 62 | NFC_ESE_SPI_CLK_1P8 | Qualcomm's files: pull-down (qupv3_se7_spi_clk_active) | reserved: not touched | as K15 |  | — |
| 63 | NFC_ESE_SPI_CS_N_1P8 | Qualcomm's files: pull-down (qupv3_se7_spi_cs_active) | reserved: not touched | as K15 |  | — |
| 64 | ALS_PROX_INT_N | none (gpio, 2 mA, input-enable), set at start; Qualcomm's files: strong pull-up (qupv3_hub_i2c0_sda_active) | not described | as K15 |  | — |
| 65 | NC | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: strong pull-up (qupv3_hub_i2c0_scl_active) | not described | as K15 |  | — |
| 66 | HAP_I2C_SDA | none (i2chub0_se1_l0, 2 mA), used by qupv3_hub_i2c1 | pull-up (hub-i2c1-data-clk-state, i2c@984000) | none |  | DIFFERS; same with K15a |
| 67 | HAP_I2C_SCL | none (i2chub0_se1_l1, 2 mA), used by qupv3_hub_i2c1 | pull-up (hub-i2c1-data-clk-state, i2c@984000) | none |  | DIFFERS; same with K15a |
| 68 | HAP_INT_N | none (gpio, 2 mA, input-enable), set at start; Qualcomm's files: strong pull-up (qupv3_hub_i2c2_sda_active) | none (haptics-int-n-state, haptics@40) | as K15 |  | same as Sony's start-up setting |
| 69 | WLC_INT_N | pull-up (gpio, 2 mA, input-enable), set at start; Qualcomm's files: strong pull-up (qupv3_hub_i2c2_scl_active) | not described | as K15 |  | — |
| 70 | SPK_AMP_I2C_SDA | none (i2chub0_se3_l0, 2 mA), used by qupv3_hub_i2c3 | pull-up (hub-i2c3-data-clk-state, i2c@98c000) | none |  | DIFFERS; same with K15a |
| 71 | SPK_AMP_I2C_SCL | none (i2chub0_se3_l1, 2 mA), used by qupv3_hub_i2c3 | pull-up (hub-i2c3-data-clk-state, i2c@98c000) | none |  | DIFFERS; same with K15a |
| 72 | APPS_I2C_0_SDA | strong pull-up (i2chub0_se4_l0, 2 mA), used by qupv3_hub_i2c4; asleep: pull-up | pull-up (hub-i2c4-data-clk-state, i2c@990000) | strong pull-up |  | DIFFERS; same with K15a |
| 73 | APPS_I2C_0_SCL | strong pull-up (i2chub0_se4_l1, 2 mA), used by qupv3_hub_i2c4; asleep: pull-up | pull-up (hub-i2c4-data-clk-state, i2c@990000) | strong pull-up |  | DIFFERS; same with K15a |
| 74 |  | Qualcomm's files: strong pull-up (qupv3_hub_i2c5_sda_active) | reserved: not touched | as K15 |  | — |
| 75 | NFC_IRQ | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: strong pull-up (qupv3_hub_i2c5_scl_active); pull-down (nfc_int_active) | pull-down (nfc-int-default-state, nfc@28) | as K15 |  | same as one of Qualcomm's states |
| 76 | TRAY_DET | Qualcomm's files: strong pull-up (qupv3_hub_i2c6_sda_active) | not described | as K15 |  | — |
| 77 | NC | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: strong pull-up (qupv3_hub_i2c6_scl_active); none (spkr_13_sd_n_active) | not described | as K15 |  | — |
| 78 | HAP_RST_N | none (gpio, 2 mA, output-low), set at start; Qualcomm's files: none (trigout_a); strong pull-up (qupv3_hub_i2c7_sda_active) | none (haptics-reset-n-state, haptics@40) | as K15 |  | same as one of Qualcomm's states |
| 79 | NC | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: strong pull-up (qupv3_hub_i2c7_scl_active) | not described | as K15 |  | — |
| 80 | IMU1_INT | Qualcomm's files: strong pull-up (qupv3_hub_i2c9_sda_active) | not described | as K15 |  | — |
| 81 | VREG_WIDEC_AVDD_2P0_EN | none (gpio, 2 mA, output-low), set at start; Qualcomm's files: strong pull-up (qupv3_hub_i2c9_scl_active) | not described | as K15 |  | — |
| 82 | VREG_TELEC_AVDD_1P3_EN | none (gpio, 2 mA, output-low), set at start | not described | as K15 |  | — |
| 83 | FORCE_USB_BOOT | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 |  | — |
| 84 | NC | pull-down (gpio, 2 mA, input-enable), node not used by anything | not described | as K15 |  | — |
| 85 | NC | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 |  | — |
| 86 | DISP_VSYNC | none (mdp_vsync, 2 mA), node not used by anything | pull-down (mdp-vsync-state, panel@0) | as K15 |  | no Sony value in use |
| 87 | HW_ID_0 | pull-up (gpio, 2 mA, input-enable), set at start | not described | as K15 |  | — |
| 88 | HW_ID_1 | pull-up (gpio, 2 mA, input-enable), set at start | not described | as K15 |  | — |
| 89 | FP_RESET_N | none (gpio, 2 mA, output-low), set at start | not described | as K15 |  | — |
| 90 | NC | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 |  | — |
| 91 | NC | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 |  | — |
| 92 | FP_INT_N | none (gpio, 2 mA, output-low), used by egistec_fp | not described | as K15 |  | — |
| 93 | NC | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 |  | — |
| 94 | PCIE0_RESET_N | Qualcomm's files: pull-down (pcie0_perst_default) | pull-down (pcie0-default-state, pcie@1c00000) | as K15 |  | same as one of Qualcomm's states |
| 95 | PCIE0_CLK_REQ_N | Qualcomm's files: pull-up (pcie0_clkreq_default) | pull-up (pcie0-default-state, pcie@1c00000) | as K15 |  | same as one of Qualcomm's states |
| 96 | PCIE0_WAKE_N | Qualcomm's files: pull-up (pcie0_wake_default) | pull-up (pcie0-default-state, pcie@1c00000) | as K15 |  | same as one of Qualcomm's states |
| 97 | NC | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: pull-down (pcie1_perst_default) | not described | as K15 |  | — |
| 98 | NC | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: pull-up (pcie1_clkreq_default) | not described | as K15 |  | — |
| 99 | NC | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: pull-up (pcie1_wake_default) | not described | as K15 |  | — |
| 100 | NC | pull-down (gpio, 2 mA, input-enable), used by sony,camera_modules@1 | not described | as K15 |  | — |
| 101 | CAM_MCLK1 | none (cam_mclk, 2 mA), used by sony,camera_modules@0 | not described | as K15 |  | — |
| 102 | CAM_MCLK2 | none (cam_aon_mclk2, 2 mA), used by sony,camera_modules@2 | not described | as K15 |  | — |
| 103 | CAM_MCLK3 | none (cam_mclk, 2 mA), used by sony,camera_modules@3 | not described | as K15 |  | — |
| 104 | NC | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 |  | — |
| 105 | NC | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 |  | — |
| 106 | NC | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 |  | — |
| 107 | WCD_RESET_N | Qualcomm's files: not stated (wcd939x_reset_active) | none (wcd-reset-n-active-state, audio-codec) | as K15 |  | not among the states of Qualcomm's files; check by hand |
| 108 | NC | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 |  | — |
| 109 | CAM3_RESET_N | none (gpio, 2 mA, output-low), used by sony,camera_modules@3 | not described | as K15 |  | — |
| 110 | NC | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 |  | — |
| 111 | NC | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 |  | — |
| 112 | NC | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 |  | — |
| 113 | CCI_I2C0_SDA | none (cci_i2c_sda0, 2 mA), set at start | none (cci0-0-default-state, cci@ac15000) | as K15 |  | same as Sony's start-up setting |
| 114 | CCI_I2C0_SCL | none (cci_i2c_scl0, 2 mA), set at start | none (cci0-0-default-state, cci@ac15000) | as K15 |  | same as Sony's start-up setting |
| 115 | CCI_I2C1_SDA | none (cci_i2c_sda1, 2 mA), set at start | none (cci0-1-default-state, cci@ac15000) | as K15 |  | same as Sony's start-up setting |
| 116 | CCI_I2C1_SCL | none (cci_i2c_scl1, 2 mA), set at start | none (cci0-1-default-state, cci@ac15000) | as K15 |  | same as Sony's start-up setting |
| 117 | CCI_I2C2_SDA | none (cci_i2c_sda2, 2 mA), set at start | none (cci1-0-default-state, cci@ac16000) | as K15 |  | same as Sony's start-up setting |
| 118 | CCI_I2C2_SCL | none (cci_i2c_scl2, 2 mA), set at start | none (cci1-0-default-state, cci@ac16000) | as K15 |  | same as Sony's start-up setting |
| 119 | DEBUG_GPIO0 | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 |  | — |
| 120 | NC | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 |  | — |
| 121 | NC | pull-down (gpio, 2 mA, input-enable), node not used by anything; Qualcomm's files: none (aux1_pcm_clk_active); none (tdm1_clk_active); none (i2s1_sck_active) | not described | as K15 |  | — |
| 122 | NC | pull-down (gpio, 2 mA, input-enable), node not used by anything; Qualcomm's files: none (aux1_pcm_din_active); none (tdm1_din_active); none (i2s1_sd0_active) | not described | as K15 |  | — |
| 123 | NC | pull-down (gpio, 2 mA, input-enable), node not used by anything; Qualcomm's files: none (aux1_pcm_ws_active); none (tdm1_ws_active); none (i2s1_ws_active) | not described | as K15 |  | — |
| 124 | NC | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: none (aux1_pcm_dout_active); none (tdm1_dout_active); none (i2s1_sd1_active) | not described | as K15 |  | — |
| 125 | NC | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 |  | — |
| 126 | HAP_I2S_CLK | none (i2s0_sck, 2 mA), set at start; Qualcomm's files: none (aux0_pcm_clk_active); none (tdm0_clk_active); none (i2s0_sck_active) | not described | as K15 |  | — |
| 127 | HAP_I2S_DOUT | none (i2s0_data0, 2 mA), set at start; Qualcomm's files: none (aux0_pcm_din_active); none (tdm0_din_active); none (i2s0_sd0_active) | not described | as K15 |  | — |
| 128 | HAP_TRG1 | none (gpio, 2 mA, output-low), set at start; Qualcomm's files: none (aux0_pcm_dout_active); none (tdm0_dout_active); none (i2s0_sd1_active) | not described | as K15 |  | — |
| 129 | HAP_I2S_SYNC | none (i2s0_ws, 2 mA), set at start; Qualcomm's files: none (aux0_pcm_ws_active); none (tdm0_ws_active); none (i2s0_ws_active) | not described | as K15 |  | — |
| 130 | UIM1_DATA_1P2 | — | not described | as K15 |  | — |
| 131 | UIM1_CLK_1P2 | — | not described | as K15 |  | — |
| 132 | UIM1_RESET_1P2 | — | not described | as K15 |  | — |
| 133 | DISP_RESET_N | none (gpio, 2 mA, output-low), node not used by anything | none (disp0-reset-n-active-state, panel@0) | as K15 |  | no Sony value in use |
| 134 | UIM2_DATA_1P8 | — | not described | as K15 |  | — |
| 135 | UIM2_CLK_1P8 | — | not described | as K15 |  | — |
| 136 | UIM2_RESET_1P8 | — | not described | as K15 |  | — |
| 137 | RF_LCD_ID_EN | none (gpio, 2 mA, output-low), set at start | not described | as K15 |  | — |
| 138 | SM_RFFE0_CLK | — | not described | as K15 |  | — |
| 139 | SM_RFFE0_DATA | — | not described | as K15 |  | — |
| 140 | SM_RFFE1_CLK | — | not described | as K15 |  | — |
| 141 | SM_RFFE1_DATA | — | not described | as K15 |  | — |
| 142 | SM_RFFE2_CLK | — | not described | as K15 |  | — |
| 143 | SM_RFFE2_DATA | — | not described | as K15 |  | — |
| 144 | NC | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 |  | — |
| 145 | HMT_AS_EN | — | not described | as K15 |  | — |
| 146 | LAA_RX_EN | — | not described | as K15 |  | — |
| 147 | PA_MUTING | — | not described | as K15 |  | — |
| 148 | WLAN_COEX_UART1_RX | — | not described | as K15 |  | — |
| 149 | WLAN_COEX_UART1_TX | — | not described | as K15 |  | — |
| 150 | GNSS_ELNA_EN0 | — | not described | as K15 |  | — |
| 151 | NC | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 |  | — |
| 152 | WCD_USBSW_RESET | — | not described | as K15 |  | — |
| 153 | NC | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 |  | — |
| 154 | SDR_GNSS_SYNC | — | not described | as K15 |  | — |
| 155 | NFC_COLD_RST | none (gpio, 2 mA, output-low), set at start | not described | as K15 |  | — |
| 156 | SDR_QLINK0_L_REQ | — | not described | as K15 |  | — |
| 157 | SDR_QLINK0_L_EN | — | not described | as K15 |  | — |
| 158 | SDR_WMSS_RESET_N | — | not described | as K15 |  | — |
| 159 | SDR_QLINK0_B_REQ | — | not described | as K15 |  | — |
| 160 | SDR_QLINK0_B_EN | — | not described | as K15 |  | — |
| 161 | TS_RESET_N | none (gpio, 2 mA, output-low), node not used by anything; Qualcomm's files: pull-up (ts_active); none (ts_release) | none (ts-reset-default-state, touchscreen@28) | as K15 |  | same as one of Qualcomm's states |
| 162 | TS_INT_N | none (gpio, 2 mA, input-enable), node not used by anything; Qualcomm's files: pull-up (ts_active); none (ts_release) | none (ts-int-default-state, touchscreen@28) | as K15 |  | same as one of Qualcomm's states |
| 163 | NC | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 |  | — |
| 164 | NC | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 |  | — |
| 165 | WCD_SWR_TX_CLK | — | not described | as K15 |  | — |
| 166 | WCD_SWR_TX_DATA0 | — | not described | as K15 |  | — |
| 167 | WCD_SWR_TX_DATA1 | — | not described | as K15 |  | — |
| 168 | WCD_SWR_RX_CLK | — | not described | as K15 |  | — |
| 169 | WCD_SWR_RX_DATA0 | — | not described | as K15 |  | — |
| 170 | WCD_SWR_RX_DATA1 | — | not described | as K15 |  | — |
| 171 | SM_DMIC1_CLK | — | not described | as K15 |  | — |
| 175 | SPK_AMP_I2S_CLK | — | not described | as K15 |  | — |
| 176 | SPK_AMP_I2S_WS | — | not described | as K15 |  | — |
| 177 | SM_DMIC3_CLK | — | not described | as K15 |  | — |
| 178 | SM_DMIC3_DATA | — | not described | as K15 |  | — |
| 179 | WCD_SWR_TX_DATA2 | — | not described | as K15 |  | — |
| 180 | SPK_AMP_I2S_ASP_DIN | — | not described | as K15 |  | — |
| 181 | SPK_AMP_I2S_ASP_DOUT | — | not described | as K15 |  | — |
| 182 | SPK_AMP_INT_N | none (gpio, 2 mA, input-enable), used by cs35l45@30 | none (spk-amp-int-n-state, speaker-amp@30) | as K15 |  | same |
| 183 | SPK_AMP_RESET_N | none (gpio, 2 mA, output-low), used by cs35l45@30 | none (spk-amp-reset-n-state, speaker-amp@30) | as K15 |  | same |
| 184 | HMT_WLAN_BT_SLIMBUS_CLK | — | not described | as K15 |  | — |
| 185 | HMT_WLAN_BT_SLIMBUS_DAT0 | — | not described | as K15 |  | — |
| 186 | NC | — | not described | as K15 |  | — |
| 187 | BLE_OOB_WAKEUP | — | not described | as K15 |  | — |
| 188 | OIS_TELE_I2C_SDA | not stated (gpio), set at start | not described | as K15 |  | — |
| 189 | OIS_TELE_I2C_SCL | not stated (gpio), set at start | not described | as K15 |  | — |
| 190 | MAG_I2C_SDA | — | not described | as K15 |  | — |
| 191 | MAG_I2C_SCL | — | not described | as K15 |  | — |
| 192 | IMU_SPI_MISO | — | not described | as K15 |  | — |
| 193 | IMU_SPI_MOSI | — | not described | as K15 |  | — |
| 194 | IMU_SPI_CLK | — | not described | as K15 |  | — |
| 195 | IMU_SPI_CS_N | — | not described | as K15 |  | — |
| 196 | SENSOR_I2C_SDA | — | not described | as K15 |  | — |
| 197 | SENSOR_I2C_SCL | — | not described | as K15 |  | — |
| 198 | NC | — | not described | as K15 |  | — |
| 199 | NC | — | not described | as K15 |  | — |
| 200 | NC | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 |  | — |
| 201 | OIS_ENABLE_TELE | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 |  | — |
| 202 | HMT_BLE_UART_TX | — | not described | as K15 |  | — |
| 203 | HMT_BLE_UART_RX | — | not described | as K15 |  | — |
| 204 | HMT_HOST_SOL_OUT | — | not described | as K15 |  | — |
| 205 | HMT_WLAN_SOL_IN | — | not described | as K15 |  | — |
| 206 | NC | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: pull-up (qupv3_hub_i2c8_sda_active) | not described | as K15 |  | — |
| 207 | NC | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: pull-up (qupv3_hub_i2c8_scl_active) | not described | as K15 |  | — |
| 208 | NC | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 |  | — |
| 209 | NC | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 |  | — |

## (a2) Pins of the power chips that Sony's phone files set

| Chip | Pin | Sony | Ours (K15) |
|---|---|---|---|
| pm8550 | 1 | high impedance, normal | not described |
| pm8550 | 2 | high impedance, normal | not described |
| pm8550 | 3 | high impedance, power source 0, normal | not described |
| pm8550 | 6 | pull-up, input-enable, power source 1, normal | pull-up (volume-down-n-state, gpio-keys) |
| pm8550 | 9 | not stated, output-low, drive-push-pull, power source 1, normal | not described |
| pm8550 | 11 | high impedance, normal | not described |
| pm8550 | 12 | pull-down, input-enable, power source 2, normal | pull-down (sd-card-det-n-state, mmc@8804000); pull-down (sd-card-det-n-state, mmc@8804000) |
| pm8550b | 1 | high impedance, normal | not described |
| pm8550b | 2 | high impedance, normal | not described |
| pm8550b | 3 | high impedance, normal | not described |
| pm8550b | 4 | high impedance, normal | not described |
| pm8550b | 5 | high impedance, power source 1, normal | not described |
| pm8550b | 6 | high impedance, power source 1, normal | not described |
| pm8550b | 7 | pull-up, input-enable, power source 1, normal | pull-up (snapshot-n-state, gpio-keys) |
| pm8550b | 8 | pull-up, input-enable, power source 1, normal | pull-up (focus-n-state, gpio-keys) |
| pm8550b | 9 | high impedance, normal | not described |
| pm8550b | 10 | high impedance, power source 0, normal | not described |
| pm8550b | 12 | high impedance, normal | not described |
| pm8550ve | 4 | high impedance, normal | not described |
| pm8550ve | 5 | high impedance, normal | not described |
| pm8550ve | 6 | high impedance, normal | not described |
| pm8550ve | 7 | high impedance, normal | not described |
| pm8550ve | 8 | not stated, output-low, drive-push-pull, power source 1 | not stated (cam-pmic-vin7-en-state, cam-pmic-vin7-regulator) |
| pm8550vs_c | 4 | high impedance, normal | not described |
| pm8550vs_c | 5 | high impedance, normal | not described |
| pm8550vs_c | 6 | high impedance, normal | not described |
| pm8550vs_d | 4 | not stated, output-low, drive-push-pull, power source 1 | not stated (cam-pmic-cs-state, pmic@75) |
| pm8550vs_e | 4 | high impedance, normal | not described |
| pm8550vs_e | 5 | high impedance, normal | not described |
| pm8550vs_e | 6 | high impedance, normal | not described |
| pm8550vs_g | 4 | not stated, output-low, drive-push-pull, power source 1 | not described |
| pm8550vs_g | 6 | high impedance, normal | not described |
| pmk8550 | 1 | high impedance, power source 1, normal | not described |
| pmk8550 | 2 | high impedance, power source 1, normal | not described |
| pmk8550 | 5 | high impedance, power source 1, normal | not described |

## (b) Voltage limits of every supply rail

| Rail | Sony's name | Sony (V) | Our name | Ours (V) | Used in our tree by | K15a drafts | Verdict |
|---|---|---|---|---|---|---|---|
| bobb1 | pm_humu_bob1 | 3.4 to 3.96 [phone's file] | vreg_bob1 | 3.4 to 3.96 | regulators-0, regulators-6, audio-codec |  | same |
| bobb2 | pm_humu_bob2 | 2.704 to 3.008 (starts at 2.72) | vreg_bob2 | 2.704 to 3.008 | regulators-0, regulators-6, regulators-7 |  | same |
| ldob1 | pm_humu_l1 | 1.8 | vreg_l1b_1p8 | 1.8 | no user in our tree |  | same |
| ldob2 | pm_humu_l2 | 3.3 [phone's file] | vreg_l2b_3p3 | — | no user in our tree |  | — |
| ldob5 | pm_humu_l5 | 3.104 | vreg_l5b_3p1 | — | phy@fd00 |  | — |
| ldob6 | pm_humu_l6 | 1.8 to 3.008 | vreg_l6b_1p8 | 1.8 to 3.008 | no user in our tree |  | same |
| ldob7 | pm_humu_l7 | 1.8 to 3.008 | vreg_l7b_1p8 | 1.8 to 3.008 | no user in our tree |  | same |
| ldob8 | pm_humu_l8 | 1.8 to 3.008 | vreg_l8b_1p8 | 1.8 to 3.008 | mmc@8804000 |  | same |
| ldob9 | pm_humu_l9 | 2.96 to 3.008 | vreg_l9b_3p0 | 2.96 to 3.008 | mmc@8804000 |  | same |
| ldob10 | pm_humu_l10 | 1.8; switched off in the phone's file [phone's file] | — | not in our tree |  |  | — |
| ldob11 | pm_humu_l11 | 1.2; switched off in the phone's file [phone's file] | — | not in our tree |  |  | — |
| ldob12 | pm_humu_l12 | 1.8 | vreg_l12b_1p8 | 1.8 | panel@0 |  | same |
| ldob13 | pm_humu_l13 | 3 | vreg_l13b_3p0 | 3 | panel@0 |  | same |
| ldob14 | pm_humu_l14 | 3.3 [phone's file] | vreg_l14b_3p3 | — | no user in our tree |  | — |
| ldob15 | pm_humu_l15 | 1.8 | vreg_l15b_1p8 | 1.8 | phy@fd00, audio-codec, wcn7850-pmu |  | same |
| ldob16 | pm_humu_l16 | 2.8 | vreg_l16b_2p8 | 2.8 | no user in our tree |  | same |
| ldob17 | pm_humu_l17 | 2.504 | vreg_l17b_2p5 | 2.504 | ufshc@1d84000 |  | same |
| ldoc1 | pm_v6c_l1 | 1.1 to 1.2 (starts at 1.2) | vreg_l1c_1p2 | 1.2 | ufshc@1d84000 |  | ours narrower, inside Sony's limits |
| ldoc2 | pm_v6c_l2 | 1.2 | — | not in our tree |  |  | — |
| ldoc3 | pm_v6c_l3 | 1.2 | vreg_l3c_1p2 | 1.2 | wcn7850-pmu |  | same |
| smpc1 | pm_v6c_s1 | 1.224 to 1.348 (starts at 1.256) | vreg_s1c_1p2 | 1.256 to 1.348 | regulators-0, regulators-1, regulators-5 … |  | ours narrower, inside Sony's limits |
| smpc2 | pm_v6c_s2 | 0.5 to 1.036 (starts at 0.852) | vreg_s2c_0p8 | 0.852 to 1.036 | wcn7850-pmu |  | ours narrower, inside Sony's limits |
| smpc3 | pm_v6c_s3 | 0.904 to 1.064 (starts at 0.976) | vreg_s3c_0p9 | 0.976 to 1.064 | regulators-2, regulators-3, regulators-4 … |  | ours narrower, inside Sony's limits |
| smpc4 | pm_v6c_s4 | 1.2 to 1.28 (starts at 1.224) | vreg_s4c_1p2 | 1.2 to 1.28 | no user in our tree |  | same |
| smpc5 | pm_v6c_s5 | 0.3 to 0.9 (starts at 0.752) | vreg_s5c_0p7 | 0.3 to 0.9 | no user in our tree |  | same |
| smpc6 | pm_v6c_s6 | 1.856 to 2 | vreg_s6c_1p8 | 1.856 to 2 | regulators-0, regulators-6, regulators-7 … |  | same |
| ldod1 | pm_v6d_l1 | 0.88 to 0.92 (starts at 0.912) | vreg_l1d_0p88 | 0.88 to 0.92 | phy@1d80000 |  | same |
| ldod3 | pm_v6d_l3 | 0.8 to 0.9 (starts at 0.832) | — | not in our tree |  |  | — |
| ldoe2 | pm_v6e_l2 | 0.864 to 0.972 (starts at 0.904) | — | not in our tree |  |  | — |
| ldoe3 | pm_v6e_l3 | 0.88 to 0.92 | vreg_l3e_0p9 | 0.88 to 0.92 | no user in our tree |  | same |
| ldog1 | pm_v6g_l1 | 0.912 to 0.92 | vreg_l1g_0p91 | 0.912 to 0.92 | no user in our tree |  | same |
| ldog2 | pm_v6g_l2 | 1.7 [phone's file] | vreg_l2g_1p7 | 1.704 | l2g-test |  | within one 8 mV step of Sony's |
| ldog3 | pm_v6g_l3 | 0.88 to 0.912 | vreg_l3g_0p91 | 0.88 to 0.912 | phy@88e8000 | 0.88 to 0.912, high-power only | same |
| smpg3 | pm_v6g_s3 | 1 to 1.1 (starts at 1.08) | — | not in our tree |  |  | — |
| ldoi1 | pm_v8_l1 | 0.88 to 0.912 | vreg_l1i_0p88 | 0.88 to 0.912 | phy@1c06000, phy@88e3000, phy@ae95000 | 0.88 to 0.912, high-power only | same |
| ldoi2 | pm_v8_l2 | 0.88 to 0.912 | vreg_l2i_0p88 | 0.88 to 0.912 | no user in our tree |  | same |
| ldoi3 | pm_v8_l3 | 1.2 | vreg_l3i_1p2 | 1.2 | phy@1c06000, phy@1d80000, phy@88e3000 … | 1.2, high-power only | same |
| smpi4 | pm_v8_s4 | 0.3 to 1.004 (starts at 0.852) | vreg_s4i_0p85 | 0.852 to 1.004 | wcn7850-pmu |  | ours narrower, inside Sony's limits |
| smpi5 | pm_v8_s5 | 0.3 to 0.7 (starts at 0.5) | — | not in our tree |  |  | — |
| ldok1 | pmr_nalojr_l1 | 0.4 to 0.92 (starts at 0.856) | — | not in our tree |  |  | — |
| ldok2 | pmr_nalojr_l2 | 0.912 | — | not in our tree |  |  | — |
| ldok3 | pmr_nalojr_l3 | 1.2 | — | not in our tree |  |  | — |
| ldok4 | pmr_nalojr_l4 | 1.2 | — | not in our tree |  |  | — |
| ldok5 | pmr_nalojr_l5 | 0.952 to 0.976 | — | not in our tree |  |  | — |
| ldok6 | pmr_nalojr_l6 | 1.776 to 1.86 | — | not in our tree |  |  | — |
| ldok7 | pmr_nalojr_l7 | 0.8 | — | not in our tree |  |  | — |
| ldom1 | pm8010m_l1 | 0.87 [phone's file] | vreg_l1m_1p1 | 1.104 | no user in our tree |  | OUTSIDE Sony's limits |
| ldom2 | pm8010m_l2 | 1.05 [phone's file] | vreg_l2m_1p056 | 1.056 | no user in our tree |  | within one 8 mV step of Sony's |
| ldom3 | pm8010m_l3 | 2.8 [phone's file] | vreg_l3m_2p8 | 2.8 | no user in our tree |  | same |
| ldom4 | pm8010m_l4 | 2.8; switched off in the phone's file [phone's file] | — | not in our tree |  |  | — |
| ldom5 | pm8010m_l5 | 1.8 [phone's file] | vreg_l5m_1p8 | 1.8 | no user in our tree |  | same |
| ldom6 | pm8010m_l6 | 2.8 [phone's file] | vreg_l6m_2p8 | 2.8 | no user in our tree |  | same |
| ldom7 | pm8010m_l7 | 2.96; switched off in the phone's file [phone's file] | — | not in our tree |  |  | — |
| ldon1 | pm8010n_l1 | 0.81 [phone's file] | vreg_l1n_1p1 | 1.104 | no user in our tree |  | OUTSIDE Sony's limits |
| ldon2 | pm8010n_l2 | 0.9 [phone's file] | vreg_l2n_1p056 | 1.056 | no user in our tree |  | OUTSIDE Sony's limits |
| ldon3 | pm8010n_l3 | 2.8 [phone's file] | vreg_l3n_1p8 | 1.8 | no user in our tree |  | OUTSIDE Sony's limits |
| ldon4 | pm8010n_l4 | 2.8 [phone's file] | vreg_l4n_1p8 | 1.8 | no user in our tree |  | OUTSIDE Sony's limits |
| ldon5 | pm8010n_l5 | 2.8 [phone's file] | vreg_l5n_2p8 | 2.8 | no user in our tree |  | same |
| ldon6 | pm8010n_l6 | 2.8 [phone's file] | vreg_l6n_2p8 | 2.8 | no user in our tree |  | same |
| ldon7 | pm8010n_l7 | 3.304; switched off in the phone's file [phone's file] | — | not in our tree |  |  | — |
| cx.lvl | pm_v8_s8_level | level-controlled | — | not in our tree |  |  | — |
| ebi.lvl | pm_v6g_s4_level | level-controlled | — | not in our tree |  |  | — |
| gfx.lvl | pm_v6d_s5_level | level-controlled | — | not in our tree |  |  | — |
| lcx.lvl | pm_v6d_s4_level | level-controlled | — | not in our tree |  |  | — |
| lmx.lvl | pm_v6d_l2_level | level-controlled | — | not in our tree |  |  | — |
| mmcx.lvl | pm_v8_s1_level | level-controlled | — | not in our tree |  |  | — |
| mss.lvl | pm_v6g_s5_level | level-controlled | — | not in our tree |  |  | — |
| mx.lvl | pm_v8_s3_level | level-controlled | — | not in our tree |  |  | — |
| mxc.lvl | pm_v6d_s3_level | level-controlled | — | not in our tree |  |  | — |
| nsp.lvl | pm_v8_s6_level | level-controlled | — | not in our tree |  |  | — |
| nsp2.lvl | pm_v6g_s1_level | level-controlled | — | not in our tree |  |  | — |
