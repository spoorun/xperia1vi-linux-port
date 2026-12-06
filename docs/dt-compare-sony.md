# Sony's device tree against ours: pin pulls and supply voltages

Made by scripts/pdx245-dt-compare.py from Sony's sources (the files given with --sony) and our compiled tree. Do not edit by hand; run the script again.

## How to read it

- Pull: none (bias-disable), pull-up (weak, the chip's ordinary one), strong pull-up (2.2 kOhm, for I2C), pull-down, keeper, or not stated.
- Sony column: 'used by X' is a state a device applies; 'set at start' is Sony's start-up list (somc_pinctrl), which sets every listed pin once; 'node not used by anything' is a node that exists but nothing applies. Where Sony's file says 'Follow QC' the states of Qualcomm's own files are listed; a pin can have several, for uses this phone may not have.
- Ours: the states our devices apply. A pin we do not describe keeps what the bootloader left; only a live reading shows that.
- Rails: the lowest and highest voltage each tree allows. This is not what each device asks for at run time, which the comparison does not cover.
- Live columns: the phone's own listings (pinconf-groups, gpio, regulator_summary), taken on K15 on 6 December 2026 shortly after a start, with the strong pull-up of GPIO 72 and 73 set by hand. For a pin: its pull, direction and level. For a rail: the voltage Linux asks for and whether Linux has it switched on; this is Linux's request, not a measurement on the board. Pins 'held by the sensor island' belong to the sensor processor until a driver of ours claims them.
- Function: what the pin or rail is for, in plain words, from Sony's own pin names and from the devices that draw from the rail in Sony's tree and in ours. 'rear camera 1' and 'rear camera 3' are Sony's camera entries 1 and 3; which is the telephoto and which the ultrawide is not established here.
- Not covered: sleep states of pins we do not describe, drive strength of pins we do not describe, and what Sony's drivers set outside the device tree.

## Summary

- SoC pins: 207 listed. Our tree describes 40 through a device in use: 25 have the same pull as Sony's, 13 differ and 2 have no Sony setting in use; 167 are not described by us at all (they keep whatever the bootloader set).
- Supply rails: 72 listed; 14 have voltage limits that are not identical to Sony's, of which 5 lie outside Sony's limits.

### Pins we describe whose pull differs

| GPIO | Sony's name | Function | Sony | Ours (K15) | Verdict |
|---|---|---|---|---|---|
| 16 | HMT_WLAN_EN | Wi-Fi | Qualcomm's files: strong pull-up (qupv3_se12_i2c_sda_active); none (qupv3_se12_spi_miso_active); pull-up (cnss_wlan_en_active) | pull-down | not among the states of Qualcomm's files; check by hand |
| 18 | HMT_SW_CTRL | Wi-Fi | Qualcomm's files: none (qupv3_se12_spi_clk_active) | pull-down | not among the states of Qualcomm's files; check by hand |
| 24 | HMT_BT_UART_CTS | Bluetooth | Qualcomm's files: none (qupv3_se14_default_cts); none (qupv3_se14_cts) | pull-down | not among the states of Qualcomm's files; check by hand |
| 27 | HMT_BT_UART_RX | Bluetooth | Qualcomm's files: pull-down (qupv3_se14_default_rx); none (qupv3_se14_rx) | pull-up | not among the states of Qualcomm's files; check by hand |
| 48 | TS_I2C_SDA | Touch screen | none (qup1_se4_l0, 2 mA), used by qupv3_se4_i2c | pull-up | DIFFERS; same with K15a |
| 49 | TS_I2C_SCL | Touch screen | none (qup1_se4_l1, 2 mA), used by qupv3_se4_i2c | pull-up | DIFFERS; same with K15a |
| 66 | HAP_I2C_SDA | Vibration | none (i2chub0_se1_l0, 2 mA), used by qupv3_hub_i2c1 | pull-up | DIFFERS; same with K15a |
| 67 | HAP_I2C_SCL | Vibration | none (i2chub0_se1_l1, 2 mA), used by qupv3_hub_i2c1 | pull-up | DIFFERS; same with K15a |
| 70 | SPK_AMP_I2C_SDA | Speakers | none (i2chub0_se3_l0, 2 mA), used by qupv3_hub_i2c3 | pull-up | DIFFERS; same with K15a |
| 71 | SPK_AMP_I2C_SCL | Speakers | none (i2chub0_se3_l1, 2 mA), used by qupv3_hub_i2c3 | pull-up | DIFFERS; same with K15a |
| 72 | APPS_I2C_0_SDA | Cameras: power chip's bus | strong pull-up (i2chub0_se4_l0, 2 mA), used by qupv3_hub_i2c4; asleep: pull-up | pull-up | DIFFERS; same with K15a |
| 73 | APPS_I2C_0_SCL | Cameras: power chip's bus | strong pull-up (i2chub0_se4_l1, 2 mA), used by qupv3_hub_i2c4; asleep: pull-up | pull-up | DIFFERS; same with K15a |
| 107 | WCD_RESET_N | Sound codec and microphones | Qualcomm's files: not stated (wcd939x_reset_active) | none | not among the states of Qualcomm's files; check by hand |

### Rails whose voltage limits differ

| Rail | Sony's name | Function | Sony (V) | Our name | Ours (V) | Verdict |
|---|---|---|---|---|---|---|
| ldob2 | pm_humu_l2 | no user named in either tree | 3.3 [phone's file] | vreg_l2b_3p3 | 3.296 | within one 8 mV step of Sony's |
| ldob14 | pm_humu_l14 | touch screen | 3.3 [phone's file] | vreg_l14b_3p3 | 3.296 | within one 8 mV step of Sony's |
| ldoc1 | pm_v6c_l1 | internal storage | 1.1 to 1.2 (starts at 1.2) | vreg_l1c_1p2 | 1.2 | ours narrower, inside Sony's limits |
| smpc1 | pm_v6c_s1 | Wi-Fi; Bluetooth; internal storage; feeds other rails | 1.224 to 1.348 (starts at 1.256) | vreg_s1c_1p2 | 1.256 to 1.348 | ours narrower, inside Sony's limits |
| smpc2 | pm_v6c_s2 | Wi-Fi | 0.5 to 1.036 (starts at 0.852) | vreg_s2c_0p8 | 0.852 to 1.036 | ours narrower, inside Sony's limits |
| smpc3 | pm_v6c_s3 | Wi-Fi; Bluetooth; feeds other rails | 0.904 to 1.064 (starts at 0.976) | vreg_s3c_0p9 | 0.976 to 1.064 | ours narrower, inside Sony's limits |
| ldog2 | pm_v6g_l2 | display | 1.7 [phone's file] | vreg_l2g_1p7 | 1.704 | within one 8 mV step of Sony's |
| smpi4 | pm_v8_s4 | Wi-Fi | 0.3 to 1.004 (starts at 0.852) | vreg_s4i_0p85 | 0.852 to 1.004 | ours narrower, inside Sony's limits |
| ldom1 | pm8010m_l1 | main camera (sensor core) | 0.87 [phone's file] | vreg_l1m_1p1 | 1.104 | OUTSIDE Sony's limits |
| ldom2 | pm8010m_l2 | front camera (sensor core) | 1.05 [phone's file] | vreg_l2m_1p056 | 1.056 | within one 8 mV step of Sony's |
| ldon1 | pm8010n_l1 | rear camera 1 (sensor core) | 0.81 [phone's file] | vreg_l1n_1p1 | 1.104 | OUTSIDE Sony's limits |
| ldon2 | pm8010n_l2 | rear camera 1 (second sensor core) | 0.9 [phone's file] | vreg_l2n_1p056 | 1.056 | OUTSIDE Sony's limits |
| ldon3 | pm8010n_l3 | rear camera 1 (focus motor) | 2.8 [phone's file] | vreg_l3n_1p8 | 1.8 | OUTSIDE Sony's limits |
| ldon4 | pm8010n_l4 | rear camera 1 (second focus motor) | 2.8 [phone's file] | vreg_l4n_1p8 | 1.8 | OUTSIDE Sony's limits |

### Rails where Linux asks a voltage other than the one Sony's tree starts the rail at

With a range in the tree, Linux asks the lowest value of our range (drivers/regulator/core.c, machine_constraints_voltage); Sony's kernel asks qcom,init-voltage. Differences of one step are left out.

| Rail | Function | Sony starts at (V) | Linux asks (V) |
|---|---|---|---|
| bobb1 | sound codec; fingerprint reader; feeds other rails | 3.4 | 3.416 (in use) |
| bobb2 | feeds other rails | 2.72 | 3 (not in use) |
| ldob9 | microSD | 2.96 | 3 (in use) |
| smpc4 | no user named in either tree | 1.224 | 1.2 (not in use) |
| smpc5 | no user named in either tree | 0.752 | 0.3 (not in use) |
| ldod1 | internal storage | 0.912 | 0.88 (not in use) |
| ldom1 | main camera (sensor core) | 0.87 | 1.104 (not in use) |
| ldon1 | rear camera 1 (sensor core) | 0.81 | 1.104 (not in use) |
| ldon2 | rear camera 1 (second sensor core) | 0.9 | 1.056 (not in use) |
| ldon3 | rear camera 1 (focus motor) | 2.8 | 1.8 (not in use) |
| ldon4 | rear camera 1 (second focus motor) | 2.8 | 1.8 (not in use) |

### What Qualcomm's Wi-Fi and Bluetooth files ask of each rail

Sony's kernel sets these voltages while Wi-Fi or Bluetooth is on (qcom,<supply>-config in pineapple-kiwi-cnss.dtsi and pineapple-kiwi-bt.dtsi). Mainline's driver for this chip sets no voltage, so the rail stays at what Linux asks.

| Rail | Wi-Fi file asks (V) | Bluetooth file asks (V) | Linux asks (V) |
|---|---|---|---|
| ldob15 | 1.8 (vdd-wlan-io) | 1.8 (bt-vdd18-aon) | 1.8 |
| ldoc3 | 1.2 (vdd-wlan-io12) | 1.2 (bt-vdd12-io) | 1.2 |
| smpc1 | 1.316 (vdd-wlan-rfa2) | 1.316 (bt-vdd-rfa1) | 1.256 |
| smpc2 | 0.976 (vdd-wlan-aon) | — | 0.852 |
| smpc3 | 0.916 (vdd-wlan-dig) | 0.916 (bt-vdd-aon), 0.916 (bt-vdd-dig), 0.916 (bt-vdd-rfaOp8) | 0.976 |
| smpc6 | 1.864 (vdd-wlan-rfa1) | 1.864 (bt-vdd-rfa2) | 1.856 |
| smpi4 | 0.94 (vdd-wlan) | — | 0.852 |
| ldok6 | 1.8 (vdd-wlan-ant-share) | 1.8 (bt-ant-ldo) | rail not in our tree |

### Pins we describe whose drive strength differs

| GPIO | Sony's name | Function | Sony or Qualcomm | Ours (K15) |
|---|---|---|---|---|
| 16 | HMT_WLAN_EN | Wi-Fi | 2 mA, 6 mA, 16 mA | 8 mA |
| 17 | HMT_BT_EN | Bluetooth | 2 mA, 6 mA | 16 mA |

### By function: Sony's pins and what our tree does with them

| Function | Pins | Our tree describes | Not described | Held by the sensor island | Reserved for the secure side |
|---|---|---|---|---|---|
| A 1.2 V bus, use not established | 2 | — | 44 APPS_1P2_I2C_SDA, 45 APPS_1P2_I2C_SCL | — | — |
| Bluetooth | 10 | 17 HMT_BT_EN, 24 HMT_BT_UART_CTS, 25 HMT_BT_UART_RFR, 26 HMT_BT_UART_TX, 27 HMT_BT_UART_RX | — | 184 HMT_WLAN_BT_SLIMBUS_CLK, 185 HMT_WLAN_BT_SLIMBUS_DAT0, 187 BLE_OOB_WAKEUP, 202 HMT_BLE_UART_TX, 203 HMT_BLE_UART_RX | — |
| Cameras | 20 | 12 CCI_I2C3_SDA, 13 CCI_I2C3_SCL, 113 CCI_I2C0_SDA, 114 CCI_I2C0_SCL, 115 CCI_I2C1_SDA, 116 CCI_I2C1_SCL, 117 CCI_I2C2_SDA, 118 CCI_I2C2_SCL | 15 CAM1_RESET_N, 81 VREG_WIDEC_AVDD_2P0_EN, 82 VREG_TELEC_AVDD_1P3_EN, 101 CAM_MCLK1, 102 CAM_MCLK2, 103 CAM_MCLK3, 109 CAM3_RESET_N, 188 OIS_TELE_I2C_SDA, 189 OIS_TELE_I2C_SCL | 1 CAM2_RESET_N, 2 CAM0_RESET_N, 201 OIS_ENABLE_TELE | — |
| Cameras: power chip's bus | 2 | 72 APPS_I2C_0_SDA, 73 APPS_I2C_0_SCL | — | — | — |
| Display | 4 | 86 DISP_VSYNC, 133 DISP_RESET_N | 53 DISP_ERR_FG, 137 RF_LCD_ID_EN | — | — |
| Fingerprint reader | 6 | — | 40 FP_SPI_MISO, 41 FP_SPI_MOSI, 42 FP_SPI_CLK, 43 FP_SPI_CS_N, 89 FP_RESET_N, 92 FP_INT_N | — | — |
| Headphone socket's switch | 1 | — | 152 WCD_USBSW_RESET | — | — |
| Mobile radio (the modem drives it) | 17 | — | 58 RF_ID_EXTENSION_1, 59 RF_ID_EXTENSION_2, 138 SM_RFFE0_CLK, 139 SM_RFFE0_DATA, 140 SM_RFFE1_CLK, 141 SM_RFFE1_DATA, 142 SM_RFFE2_CLK, 143 SM_RFFE2_DATA, 146 LAA_RX_EN, 147 PA_MUTING, 150 GNSS_ELNA_EN0, 154 SDR_GNSS_SYNC, 156 SDR_QLINK0_L_REQ, 157 SDR_QLINK0_L_EN, 158 SDR_WMSS_RESET_N, 159 SDR_QLINK0_B_REQ, 160 SDR_QLINK0_B_EN | — | — |
| NFC secure element (payments) | 4 | — | — | — | 60 NFC_ESE_SPI_MISO_1P8, 61 NFC_ESE_SPI_MOSI_1P8, 62 NFC_ESE_SPI_CLK_1P8, 63 NFC_ESE_SPI_CS_N_1P8 |
| NFC, and the eSIM behind it | 6 | 32 NFC_I2C_SDA, 33 NFC_I2C_SCL, 34 NFC_EN, 35 NFC_CLK_REQ, 75 NFC_IRQ | 155 NFC_COLD_RST | — | — |
| SIM and card tray | 2 | — | 47 TRAY_DET, 76 TRAY_DET | — | — |
| SIM cards | 6 | — | 130 UIM1_DATA_1P2, 131 UIM1_CLK_1P2, 132 UIM1_RESET_1P2, 134 UIM2_DATA_1P8, 135 UIM2_CLK_1P8, 136 UIM2_RESET_1P8 | — | — |
| Sensors (the sensor processor runs them) | 10 | — | 64 ALS_PROX_INT_N, 80 IMU1_INT | 190 MAG_I2C_SDA, 191 MAG_I2C_SCL, 192 IMU_SPI_MISO, 193 IMU_SPI_MOSI, 194 IMU_SPI_CLK, 195 IMU_SPI_CS_N, 196 SENSOR_I2C_SDA, 197 SENSOR_I2C_SCL | — |
| Service, debug, hardware version | 6 | — | 0 SW_SERVICE, 30 DEBUG_UART_TX, 31 DEBUG_UART_RX, 87 HW_ID_0, 88 HW_ID_1, 119 DEBUG_GPIO0 | — | — |
| Sound codec and microphones | 11 | 107 WCD_RESET_N | — | 165 WCD_SWR_TX_CLK, 166 WCD_SWR_TX_DATA0, 167 WCD_SWR_TX_DATA1, 168 WCD_SWR_RX_CLK, 169 WCD_SWR_RX_DATA0, 170 WCD_SWR_RX_DATA1, 171 SM_DMIC1_CLK, 177 SM_DMIC3_CLK, 178 SM_DMIC3_DATA, 179 WCD_SWR_TX_DATA2 | — |
| Speakers | 8 | 70 SPK_AMP_I2C_SDA, 71 SPK_AMP_I2C_SCL, 182 SPK_AMP_INT_N, 183 SPK_AMP_RESET_N | — | 175 SPK_AMP_I2S_CLK, 176 SPK_AMP_I2S_WS, 180 SPK_AMP_I2S_ASP_DIN, 181 SPK_AMP_I2S_ASP_DOUT | — |
| Touch screen | 4 | 48 TS_I2C_SDA, 49 TS_I2C_SCL, 161 TS_RESET_N, 162 TS_INT_N | — | — | — |
| USB | 2 | — | 29 USB_CC_DIR, 83 FORCE_USB_BOOT | — | — |
| Vibration | 8 | 66 HAP_I2C_SDA, 67 HAP_I2C_SCL, 68 HAP_INT_N, 78 HAP_RST_N | 126 HAP_I2S_CLK, 127 HAP_I2S_DOUT, 128 HAP_TRG1, 129 HAP_I2S_SYNC | — | — |
| Wi-Fi | 11 | 16 HMT_WLAN_EN, 18 HMT_SW_CTRL, 94 PCIE0_RESET_N, 95 PCIE0_CLK_REQ_N, 96 PCIE0_WAKE_N | 19 HMT_SW_CTRL_WL_CX, 145 HMT_AS_EN, 148 WLAN_COEX_UART1_RX, 149 WLAN_COEX_UART1_TX | 204 HMT_HOST_SOL_OUT, 205 HMT_WLAN_SOL_IN | — |
| Wireless charging | 3 | — | 56 WLC_I2C_SDA, 57 WLC_I2C_SCL, 69 WLC_INT_N | — | — |
| No name in Sony's file | 5 | — | — | — | 5 |
| Not connected | 59 | — | 46 | 13 | — |

Live reading of the pins we do not describe: 58 have the pull Sony's files give; 5 are held low by a pull-down where Sony drives them low; 45 are held by the sensor island; 26 have no Sony setting in use to compare with; 24 differ or need a look (table below).

### Pins we do not describe whose live pull differs from Sony's

| GPIO | Sony's name | Function | Sony | Live on the phone | Verdict |
|---|---|---|---|---|---|
| 19 | HMT_SW_CTRL_WL_CX | Wi-Fi | Qualcomm's files: none (qupv3_se12_spi_cs_active) | pull-down, input high | live: not among the states of Qualcomm's files; check by hand |
| 40 | FP_SPI_MISO | Fingerprint reader | Qualcomm's files: strong pull-up (qupv3_se2_i2c_sda_active); none (qupv3_se2_spi_miso_active) | pull-down, input low | live: not among the states of Qualcomm's files; check by hand |
| 41 | FP_SPI_MOSI | Fingerprint reader | Qualcomm's files: strong pull-up (qupv3_se2_i2c_scl_active); none (qupv3_se2_spi_mosi_active) | pull-down, input low | live: not among the states of Qualcomm's files; check by hand |
| 42 | FP_SPI_CLK | Fingerprint reader | Qualcomm's files: none (qupv3_se2_spi_clk_active) | pull-down, input low | live: not among the states of Qualcomm's files; check by hand |
| 43 | FP_SPI_CS_N | Fingerprint reader | Qualcomm's files: none (qupv3_se2_spi_cs_active) | pull-down, input low | live: not among the states of Qualcomm's files; check by hand |
| 47 | TRAY_DET | SIM and card tray | Qualcomm's files: none (qupv3_se3_spi_cs_active) | pull-up, input high | live: not among the states of Qualcomm's files; check by hand |
| 69 | WLC_INT_N | Wireless charging | pull-up (gpio, 2 mA, input-enable), set at start; Qualcomm's files: strong pull-up (qupv3_hub_i2c2_scl_active) | pull-down, input low | live: differs from Sony's start-up setting |
| 76 | TRAY_DET | SIM and card tray | Qualcomm's files: strong pull-up (qupv3_hub_i2c6_sda_active) | pull-up, input high | live: not among the states of Qualcomm's files; check by hand |
| 80 | IMU1_INT | Sensors (the sensor processor runs them) | Qualcomm's files: strong pull-up (qupv3_hub_i2c9_sda_active) | none, input low | live: not among the states of Qualcomm's files; check by hand |
| 87 | HW_ID_0 | Service, debug, hardware version | pull-up (gpio, 2 mA, input-enable), set at start | pull-down, input low | live: differs from Sony's start-up setting |
| 88 | HW_ID_1 | Service, debug, hardware version | pull-up (gpio, 2 mA, input-enable), set at start | pull-down, input low | live: differs from Sony's start-up setting |
| 91 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start | pull-up, output high | live: differs from Sony's start-up setting |
| 101 | CAM_MCLK1 | Cameras | none (cam_mclk, 2 mA), used by sony,camera_modules@0 | pull-down, input low | live: DIFFERS |
| 102 | CAM_MCLK2 | Cameras | none (cam_aon_mclk2, 2 mA), used by sony,camera_modules@2 | pull-down, input low | live: DIFFERS |
| 103 | CAM_MCLK3 | Cameras | none (cam_mclk, 2 mA), used by sony,camera_modules@3 | pull-down, input low | live: DIFFERS |
| 121 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), node not used by anything; Qualcomm's files: none (aux1_pcm_clk_active); none (tdm1_clk_active); none (i2s1_sck_active) | pull-down, input low | live: not among the states of Qualcomm's files; check by hand |
| 122 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), node not used by anything; Qualcomm's files: none (aux1_pcm_din_active); none (tdm1_din_active); none (i2s1_sd0_active) | pull-down, input low | live: not among the states of Qualcomm's files; check by hand |
| 123 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), node not used by anything; Qualcomm's files: none (aux1_pcm_ws_active); none (tdm1_ws_active); none (i2s1_ws_active) | pull-down, input low | live: not among the states of Qualcomm's files; check by hand |
| 126 | HAP_I2S_CLK | Vibration | none (i2s0_sck, 2 mA), set at start; Qualcomm's files: none (aux0_pcm_clk_active); none (tdm0_clk_active); none (i2s0_sck_active) | pull-down, input low | live: differs from Sony's start-up setting |
| 127 | HAP_I2S_DOUT | Vibration | none (i2s0_data0, 2 mA), set at start; Qualcomm's files: none (aux0_pcm_din_active); none (tdm0_din_active); none (i2s0_sd0_active) | pull-down, input low | live: differs from Sony's start-up setting |
| 129 | HAP_I2S_SYNC | Vibration | none (i2s0_ws, 2 mA), set at start; Qualcomm's files: none (aux0_pcm_ws_active); none (tdm0_ws_active); none (i2s0_ws_active) | pull-down, input low | live: differs from Sony's start-up setting |
| 144 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start | none, output low | live: differs from Sony's start-up setting |
| 188 | OIS_TELE_I2C_SDA | Cameras | not stated (gpio), set at start | none, input low | live: differs from Sony's start-up setting |
| 189 | OIS_TELE_I2C_SCL | Cameras | not stated (gpio), set at start | none, input low | live: differs from Sony's start-up setting |

## (a) Pull on every SoC pin

| GPIO | Sony's name | Function | Sony | Ours (K15) | K15a drafts | Live on the phone | Verdict |
|---|---|---|---|---|---|---|---|
| 0 | SW_SERVICE | Service, debug, hardware version | pull-up (gpio, 2 mA, input-enable), set at start; Qualcomm's files: pull-up (qupv3_se8_i2c_sda_active); none (qupv3_se8_spi_miso_active); pull-up (qupv3_se8_i3c_sda_active) … | not described | as K15 | pull-up, input high | live: same as one of Qualcomm's states |
| 1 | CAM2_RESET_N | Cameras | none (gpio, 2 mA, output-low), used by sony,camera_modules@2 | not described | as K15 | held by the sensor island, not ours to set | — |
| 2 | CAM0_RESET_N | Cameras | none (gpio, 2 mA, output-low), used by sony,camera_modules@1 | not described | as K15 | held by the sensor island, not ours to set | — |
| 3 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: none (qupv3_se8_spi_cs_active) | not described | as K15 | held by the sensor island, not ours to set | — |
| 4 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: pull-up (qupv3_se9_i2c_sda_active); none (qupv3_se9_spi_miso_active) | not described | as K15 | held by the sensor island, not ours to set | — |
| 5 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: pull-up (qupv3_se9_i2c_scl_active); none (qupv3_se9_spi_mosi_active) | not described | as K15 | held by the sensor island, not ours to set | — |
| 6 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: none (qupv3_se9_spi_clk_active) | not described | as K15 | held by the sensor island, not ours to set | — |
| 7 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: none (qupv3_se9_spi_cs_active) | not described | as K15 | held by the sensor island, not ours to set | — |
| 8 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: pull-up (qupv3_se10_i2c_sda_active); none (qupv3_se10_spi_miso_active); pull-up (qupv3_se10_i3c_sda_active) … | not described | as K15 | pull-down, input low | live: same as Sony's start-up setting |
| 9 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: pull-up (qupv3_se10_i2c_scl_active); none (qupv3_se10_spi_mosi_active); pull-up (qupv3_se10_i3c_scl_active) … | not described | as K15 | pull-down, input low | live: same as Sony's start-up setting |
| 10 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: none (qupv3_se10_spi_clk_active) | not described | as K15 | pull-down, input low | live: same as Sony's start-up setting |
| 11 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: none (qupv3_se10_spi_cs_active) | not described | as K15 | pull-down, input low | live: same as Sony's start-up setting |
| 12 | CCI_I2C3_SDA | Cameras | none (cci_i2c_sda3, 2 mA), set at start; Qualcomm's files: pull-up (qupv3_se11_i2c_sda_active); none (qupv3_se11_spi_miso_active); pull-up (qupv3_se11_i3c_sda_active) … | none (cci1-1-default-state, cci@ac16000) | as K15 | none, input low | same as one of Qualcomm's states |
| 13 | CCI_I2C3_SCL | Cameras | none (cci_i2c_scl3, 2 mA), set at start; Qualcomm's files: pull-up (qupv3_se11_i2c_scl_active); none (qupv3_se11_spi_mosi_active); pull-up (qupv3_se11_i3c_scl_active) … | none (cci1-1-default-state, cci@ac16000) | as K15 | none, input low | same as one of Qualcomm's states |
| 14 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: none (qupv3_se11_spi_clk_active) | not described | as K15 | pull-down, input low | live: same as Sony's start-up setting |
| 15 | CAM1_RESET_N | Cameras | none (gpio, 2 mA, output-low), used by sony,camera_modules@0 | not described | as K15 | pull-down, input low | live: held low by a pull-down where Sony drives low |
| 16 | HMT_WLAN_EN | Wi-Fi | Qualcomm's files: strong pull-up (qupv3_se12_i2c_sda_active); none (qupv3_se12_spi_miso_active); pull-up (cnss_wlan_en_active) | pull-down (wlan-en-state, wcn7850-pmu) | as K15 | pull-down, output high | not among the states of Qualcomm's files; check by hand |
| 17 | HMT_BT_EN | Bluetooth | Qualcomm's files: strong pull-up (qupv3_se12_i2c_scl_active); none (qupv3_se12_spi_mosi_active) | none (bt-default-state, wcn7850-pmu) | as K15 | none, output high | same as one of Qualcomm's states |
| 18 | HMT_SW_CTRL | Wi-Fi | Qualcomm's files: none (qupv3_se12_spi_clk_active) | pull-down (bt-default-state, wcn7850-pmu) | as K15 | pull-down, input high | not among the states of Qualcomm's files; check by hand |
| 19 | HMT_SW_CTRL_WL_CX | Wi-Fi | Qualcomm's files: none (qupv3_se12_spi_cs_active) | not described | as K15 | pull-down, input high | live: not among the states of Qualcomm's files; check by hand |
| 20 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: strong pull-up (qupv3_se13_i2c_sda_active); none (qupv3_se13_spi_miso_active); none (qupv3_se13_q2spi_miso_active) | not described | as K15 | pull-down, input low | live: same as Sony's start-up setting |
| 21 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: strong pull-up (qupv3_se13_i2c_scl_active); none (qupv3_se13_spi_mosi_active); pull-down (qupv3_se13_q2spi_mosi_active) | not described | as K15 | pull-down, input low | live: same as one of Qualcomm's states |
| 22 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: none (qupv3_se13_spi_clk_active); pull-down (qupv3_se13_q2spi_clk_active) | not described | as K15 | pull-down, input low | live: same as one of Qualcomm's states |
| 23 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: none (qupv3_se13_spi_cs_active); pull-down (qupv3_se13_q2spi_doorbell_active) | not described | as K15 | pull-down, input low | live: same as one of Qualcomm's states |
| 24 | HMT_BT_UART_CTS | Bluetooth | Qualcomm's files: none (qupv3_se14_default_cts); none (qupv3_se14_cts) | pull-down (qup-uart14-cts-rts-state, serial@898000) | as K15 | pull-down, input low | not among the states of Qualcomm's files; check by hand |
| 25 | HMT_BT_UART_RFR | Bluetooth | Qualcomm's files: pull-down (qupv3_se14_default_rts); pull-down (qupv3_se14_rts) | pull-down (qup-uart14-cts-rts-state, serial@898000) | as K15 | pull-down, input low | same as one of Qualcomm's states |
| 26 | HMT_BT_UART_TX | Bluetooth | Qualcomm's files: pull-up (qupv3_se14_default_tx); pull-up (qupv3_se14_tx) | pull-up (qup-uart14-default-state, serial@898000) | as K15 | pull-up, input high | same as one of Qualcomm's states |
| 27 | HMT_BT_UART_RX | Bluetooth | Qualcomm's files: pull-down (qupv3_se14_default_rx); none (qupv3_se14_rx) | pull-up (qup-uart14-default-state, serial@898000) | as K15 | pull-up, input high | not among the states of Qualcomm's files; check by hand |
| 28 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 | pull-down, input low | live: same as Sony's start-up setting |
| 29 | USB_CC_DIR | USB | Qualcomm's files: pull-down (usb3phy_portselect_default); pull-down (usb3phy_portselect_gpio) | not described | as K15 | pull-down, input low | live: same as one of Qualcomm's states |
| 30 | DEBUG_UART_TX | Service, debug, hardware version | Qualcomm's files: none (qupv3_se15_2uart_tx_active) | not described | as K15 | none, output low | live: same as one of Qualcomm's states |
| 31 | DEBUG_UART_RX | Service, debug, hardware version | Qualcomm's files: none (qupv3_se15_2uart_rx_active) | not described | as K15 | none, output low | live: same as one of Qualcomm's states |
| 32 | NFC_I2C_SDA | NFC, and the eSIM behind it | Qualcomm's files: pull-up (qupv3_se0_i2c_sda_active); pull-up (qupv3_se0_i3c_sda_active); none (qupv3_se0_i3c_disable) … | pull-up (qup-i2c0-data-clk-state, i2c@a80000) | as K15 | pull-up, input high | same as one of Qualcomm's states |
| 33 | NFC_I2C_SCL | NFC, and the eSIM behind it | Qualcomm's files: pull-up (qupv3_se0_i2c_scl_active); pull-up (qupv3_se0_i3c_scl_active); none (qupv3_se0_i3c_disable) … | pull-up (qup-i2c0-data-clk-state, i2c@a80000) | as K15 | pull-up, input high | same as one of Qualcomm's states |
| 34 | NFC_EN | NFC, and the eSIM behind it | Qualcomm's files: none (qupv3_se0_spi_clk_active); none (nfc_enable_active) | none (nfc-en-default-state, nfc@28) | as K15 | none, output low | same as one of Qualcomm's states |
| 35 | NFC_CLK_REQ | NFC, and the eSIM behind it | Qualcomm's files: none (qupv3_se0_spi_cs_active); none (nfc_enable_active) | none (nfc-en-default-state, nfc@28) | as K15 | none, input low | same as one of Qualcomm's states |
| 36 |  | No name in Sony's file | Qualcomm's files: pull-up (qupv3_se1_i2c_sda_active); none (qupv3_se1_spi_miso_active) | reserved: not touched | as K15 | not stated | — |
| 37 |  | No name in Sony's file | Qualcomm's files: pull-up (qupv3_se1_i2c_scl_active); none (qupv3_se1_spi_mosi_active) | reserved: not touched | as K15 | not stated | — |
| 38 |  | No name in Sony's file | Qualcomm's files: none (qupv3_se1_spi_clk_active) | reserved: not touched | as K15 | not stated | — |
| 39 |  | No name in Sony's file | Qualcomm's files: none (qupv3_se1_spi_cs_active) | reserved: not touched | as K15 | not stated | — |
| 40 | FP_SPI_MISO | Fingerprint reader | Qualcomm's files: strong pull-up (qupv3_se2_i2c_sda_active); none (qupv3_se2_spi_miso_active) | not described | as K15 | pull-down, input low | live: not among the states of Qualcomm's files; check by hand |
| 41 | FP_SPI_MOSI | Fingerprint reader | Qualcomm's files: strong pull-up (qupv3_se2_i2c_scl_active); none (qupv3_se2_spi_mosi_active) | not described | as K15 | pull-down, input low | live: not among the states of Qualcomm's files; check by hand |
| 42 | FP_SPI_CLK | Fingerprint reader | Qualcomm's files: none (qupv3_se2_spi_clk_active) | not described | as K15 | pull-down, input low | live: not among the states of Qualcomm's files; check by hand |
| 43 | FP_SPI_CS_N | Fingerprint reader | Qualcomm's files: none (qupv3_se2_spi_cs_active) | not described | as K15 | pull-down, input low | live: not among the states of Qualcomm's files; check by hand |
| 44 | APPS_1P2_I2C_SDA | A 1.2 V bus, use not established | Qualcomm's files: strong pull-up (qupv3_se3_i2c_sda_active); none (qupv3_se3_spi_miso_active) | not described | as K15 | strong pull-up, input high | live: same as one of Qualcomm's states |
| 45 | APPS_1P2_I2C_SCL | A 1.2 V bus, use not established | Qualcomm's files: strong pull-up (qupv3_se3_i2c_scl_active); none (qupv3_se3_spi_mosi_active) | not described | as K15 | strong pull-up, input high | live: same as one of Qualcomm's states |
| 46 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: none (qupv3_se3_spi_clk_active) | not described | as K15 | pull-down, input low | live: same as Sony's start-up setting |
| 47 | TRAY_DET | SIM and card tray | Qualcomm's files: none (qupv3_se3_spi_cs_active) | not described | as K15 | pull-up, input high | live: not among the states of Qualcomm's files; check by hand |
| 48 | TS_I2C_SDA | Touch screen | none (qup1_se4_l0, 2 mA), used by qupv3_se4_i2c | pull-up (qup-i2c4-data-clk-state, i2c@a90000) | none | pull-up, input high | DIFFERS; same with K15a |
| 49 | TS_I2C_SCL | Touch screen | none (qup1_se4_l1, 2 mA), used by qupv3_se4_i2c | pull-up (qup-i2c4-data-clk-state, i2c@a90000) | none | pull-up, input high | DIFFERS; same with K15a |
| 50 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: pull-down (qupv3_se4_spi_clk_active) | not described | as K15 | pull-down, input low | live: same as one of Qualcomm's states |
| 51 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: pull-down (qupv3_se4_spi_cs_active) | not described | as K15 | pull-down, input low | live: same as one of Qualcomm's states |
| 52 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: strong pull-up (qupv3_se5_i2c_sda_active); none (qupv3_se5_spi_miso_active) | not described | as K15 | pull-down, input low | live: same as Sony's start-up setting |
| 53 | DISP_ERR_FG | Display | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: strong pull-up (qupv3_se5_i2c_scl_active); none (qupv3_se5_spi_mosi_active) | not described | as K15 | pull-down, input low | live: same as Sony's start-up setting |
| 54 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: none (qupv3_se5_spi_clk_active) | not described | as K15 | pull-down, input low | live: same as Sony's start-up setting |
| 55 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: none (qupv3_se5_spi_cs_active) | not described | as K15 | pull-down, input low | live: same as Sony's start-up setting |
| 56 | WLC_I2C_SDA | Wireless charging | none (qup1_se6_l0, 2 mA), node not used by anything; Qualcomm's files: pull-up (qupv3_se6_i2c_sda_active); none (qupv3_se6_spi_miso_active) | not described | as K15 | pull-up, input high | live: same as one of Qualcomm's states |
| 57 | WLC_I2C_SCL | Wireless charging | none (qup1_se6_l1, 2 mA), node not used by anything; Qualcomm's files: pull-up (qupv3_se6_i2c_scl_active); none (qupv3_se6_spi_mosi_active) | not described | as K15 | pull-up, input high | live: same as one of Qualcomm's states |
| 58 | RF_ID_EXTENSION_1 | Mobile radio (the modem drives it) | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: none (qupv3_se6_spi_clk_active) | not described | as K15 | pull-down, input low | live: same as Sony's start-up setting |
| 59 | RF_ID_EXTENSION_2 | Mobile radio (the modem drives it) | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: none (qupv3_se6_spi_cs_active) | not described | as K15 | pull-down, input low | live: same as Sony's start-up setting |
| 60 | NFC_ESE_SPI_MISO_1P8 | NFC secure element (payments) | Qualcomm's files: strong pull-up (qupv3_se7_i2c_sda_active); pull-down (qupv3_se7_spi_miso_active) | reserved: not touched | as K15 | not stated | — |
| 61 | NFC_ESE_SPI_MOSI_1P8 | NFC secure element (payments) | Qualcomm's files: strong pull-up (qupv3_se7_i2c_scl_active); pull-down (qupv3_se7_spi_mosi_active) | reserved: not touched | as K15 | not stated | — |
| 62 | NFC_ESE_SPI_CLK_1P8 | NFC secure element (payments) | Qualcomm's files: pull-down (qupv3_se7_spi_clk_active) | reserved: not touched | as K15 | not stated | — |
| 63 | NFC_ESE_SPI_CS_N_1P8 | NFC secure element (payments) | Qualcomm's files: pull-down (qupv3_se7_spi_cs_active) | reserved: not touched | as K15 | not stated | — |
| 64 | ALS_PROX_INT_N | Sensors (the sensor processor runs them) | none (gpio, 2 mA, input-enable), set at start; Qualcomm's files: strong pull-up (qupv3_hub_i2c0_sda_active) | not described | as K15 | none, input high | live: same as Sony's start-up setting |
| 65 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: strong pull-up (qupv3_hub_i2c0_scl_active) | not described | as K15 | pull-down, input low | live: same as Sony's start-up setting |
| 66 | HAP_I2C_SDA | Vibration | none (i2chub0_se1_l0, 2 mA), used by qupv3_hub_i2c1 | pull-up (hub-i2c1-data-clk-state, i2c@984000) | none | pull-up, input high | DIFFERS; same with K15a |
| 67 | HAP_I2C_SCL | Vibration | none (i2chub0_se1_l1, 2 mA), used by qupv3_hub_i2c1 | pull-up (hub-i2c1-data-clk-state, i2c@984000) | none | pull-up, input high | DIFFERS; same with K15a |
| 68 | HAP_INT_N | Vibration | none (gpio, 2 mA, input-enable), set at start; Qualcomm's files: strong pull-up (qupv3_hub_i2c2_sda_active) | none (haptics-int-n-state, haptics@40) | as K15 | none, input high | same as Sony's start-up setting |
| 69 | WLC_INT_N | Wireless charging | pull-up (gpio, 2 mA, input-enable), set at start; Qualcomm's files: strong pull-up (qupv3_hub_i2c2_scl_active) | not described | as K15 | pull-down, input low | live: differs from Sony's start-up setting |
| 70 | SPK_AMP_I2C_SDA | Speakers | none (i2chub0_se3_l0, 2 mA), used by qupv3_hub_i2c3 | pull-up (hub-i2c3-data-clk-state, i2c@98c000) | none | pull-up, input high | DIFFERS; same with K15a |
| 71 | SPK_AMP_I2C_SCL | Speakers | none (i2chub0_se3_l1, 2 mA), used by qupv3_hub_i2c3 | pull-up (hub-i2c3-data-clk-state, i2c@98c000) | none | pull-up, input high | DIFFERS; same with K15a |
| 72 | APPS_I2C_0_SDA | Cameras: power chip's bus | strong pull-up (i2chub0_se4_l0, 2 mA), used by qupv3_hub_i2c4; asleep: pull-up | pull-up (hub-i2c4-data-clk-state, i2c@990000) | strong pull-up | strong pull-up, input high | DIFFERS; same with K15a |
| 73 | APPS_I2C_0_SCL | Cameras: power chip's bus | strong pull-up (i2chub0_se4_l1, 2 mA), used by qupv3_hub_i2c4; asleep: pull-up | pull-up (hub-i2c4-data-clk-state, i2c@990000) | strong pull-up | strong pull-up, input high | DIFFERS; same with K15a |
| 74 |  | No name in Sony's file | Qualcomm's files: strong pull-up (qupv3_hub_i2c5_sda_active) | reserved: not touched | as K15 | not stated | — |
| 75 | NFC_IRQ | NFC, and the eSIM behind it | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: strong pull-up (qupv3_hub_i2c5_scl_active); pull-down (nfc_int_active) | pull-down (nfc-int-default-state, nfc@28) | as K15 | pull-down, input low | same as one of Qualcomm's states |
| 76 | TRAY_DET | SIM and card tray | Qualcomm's files: strong pull-up (qupv3_hub_i2c6_sda_active) | not described | as K15 | pull-up, input high | live: not among the states of Qualcomm's files; check by hand |
| 77 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: strong pull-up (qupv3_hub_i2c6_scl_active); none (spkr_13_sd_n_active) | not described | as K15 | pull-down, input low | live: same as Sony's start-up setting |
| 78 | HAP_RST_N | Vibration | none (gpio, 2 mA, output-low), set at start; Qualcomm's files: none (trigout_a); strong pull-up (qupv3_hub_i2c7_sda_active) | none (haptics-reset-n-state, haptics@40) | as K15 | none, output high | same as one of Qualcomm's states |
| 79 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: strong pull-up (qupv3_hub_i2c7_scl_active) | not described | as K15 | pull-down, input low | live: same as Sony's start-up setting |
| 80 | IMU1_INT | Sensors (the sensor processor runs them) | Qualcomm's files: strong pull-up (qupv3_hub_i2c9_sda_active) | not described | as K15 | none, input low | live: not among the states of Qualcomm's files; check by hand |
| 81 | VREG_WIDEC_AVDD_2P0_EN | Cameras | none (gpio, 2 mA, output-low), set at start; Qualcomm's files: strong pull-up (qupv3_hub_i2c9_scl_active) | not described | as K15 | none, output low | live: same as Sony's start-up setting |
| 82 | VREG_TELEC_AVDD_1P3_EN | Cameras | none (gpio, 2 mA, output-low), set at start | not described | as K15 | none, output low | live: same as Sony's start-up setting |
| 83 | FORCE_USB_BOOT | USB | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 | pull-down, input low | live: same as Sony's start-up setting |
| 84 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), node not used by anything | not described | as K15 | pull-down, input low | live: no Sony value in use |
| 85 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 | pull-down, input low | live: same as Sony's start-up setting |
| 86 | DISP_VSYNC | Display | none (mdp_vsync, 2 mA), node not used by anything | pull-down (mdp-vsync-state, panel@0) | as K15 | pull-down, input low | no Sony value in use |
| 87 | HW_ID_0 | Service, debug, hardware version | pull-up (gpio, 2 mA, input-enable), set at start | not described | as K15 | pull-down, input low | live: differs from Sony's start-up setting |
| 88 | HW_ID_1 | Service, debug, hardware version | pull-up (gpio, 2 mA, input-enable), set at start | not described | as K15 | pull-down, input low | live: differs from Sony's start-up setting |
| 89 | FP_RESET_N | Fingerprint reader | none (gpio, 2 mA, output-low), set at start | not described | as K15 | pull-down, input low | live: held low by a pull-down where Sony drives low |
| 90 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 | pull-down, input low | live: same as Sony's start-up setting |
| 91 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 | pull-up, output high | live: differs from Sony's start-up setting |
| 92 | FP_INT_N | Fingerprint reader | none (gpio, 2 mA, output-low), used by egistec_fp | not described | as K15 | pull-down, input low | live: held low by a pull-down where Sony drives low |
| 93 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 | pull-down, input low | live: same as Sony's start-up setting |
| 94 | PCIE0_RESET_N | Wi-Fi | Qualcomm's files: pull-down (pcie0_perst_default) | pull-down (pcie0-default-state, pcie@1c00000) | as K15 | pull-down, output high | same as one of Qualcomm's states |
| 95 | PCIE0_CLK_REQ_N | Wi-Fi | Qualcomm's files: pull-up (pcie0_clkreq_default) | pull-up (pcie0-default-state, pcie@1c00000) | as K15 | pull-up, input low | same as one of Qualcomm's states |
| 96 | PCIE0_WAKE_N | Wi-Fi | Qualcomm's files: pull-up (pcie0_wake_default) | pull-up (pcie0-default-state, pcie@1c00000) | as K15 | pull-up, input high | same as one of Qualcomm's states |
| 97 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: pull-down (pcie1_perst_default) | not described | as K15 | pull-down, input low | live: same as one of Qualcomm's states |
| 98 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: pull-up (pcie1_clkreq_default) | not described | as K15 | pull-up, input high | live: same as one of Qualcomm's states |
| 99 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: pull-up (pcie1_wake_default) | not described | as K15 | pull-down, input low | live: same as Sony's start-up setting |
| 100 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), used by sony,camera_modules@1 | not described | as K15 | pull-down, input low | live: same |
| 101 | CAM_MCLK1 | Cameras | none (cam_mclk, 2 mA), used by sony,camera_modules@0 | not described | as K15 | pull-down, input low | live: DIFFERS |
| 102 | CAM_MCLK2 | Cameras | none (cam_aon_mclk2, 2 mA), used by sony,camera_modules@2 | not described | as K15 | pull-down, input low | live: DIFFERS |
| 103 | CAM_MCLK3 | Cameras | none (cam_mclk, 2 mA), used by sony,camera_modules@3 | not described | as K15 | pull-down, input low | live: DIFFERS |
| 104 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 | pull-down, input low | live: same as Sony's start-up setting |
| 105 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 | pull-down, input low | live: same as Sony's start-up setting |
| 106 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 | pull-down, input low | live: same as Sony's start-up setting |
| 107 | WCD_RESET_N | Sound codec and microphones | Qualcomm's files: not stated (wcd939x_reset_active) | none (wcd-reset-n-active-state, audio-codec) | as K15 | none, output high | not among the states of Qualcomm's files; check by hand |
| 108 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 | pull-down, input low | live: same as Sony's start-up setting |
| 109 | CAM3_RESET_N | Cameras | none (gpio, 2 mA, output-low), used by sony,camera_modules@3 | not described | as K15 | pull-down, input low | live: held low by a pull-down where Sony drives low |
| 110 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 | pull-down, input low | live: same as Sony's start-up setting |
| 111 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 | pull-down, input low | live: same as Sony's start-up setting |
| 112 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 | pull-down, input low | live: same as Sony's start-up setting |
| 113 | CCI_I2C0_SDA | Cameras | none (cci_i2c_sda0, 2 mA), set at start | none (cci0-0-default-state, cci@ac15000) | as K15 | none, input low | same as Sony's start-up setting |
| 114 | CCI_I2C0_SCL | Cameras | none (cci_i2c_scl0, 2 mA), set at start | none (cci0-0-default-state, cci@ac15000) | as K15 | none, input low | same as Sony's start-up setting |
| 115 | CCI_I2C1_SDA | Cameras | none (cci_i2c_sda1, 2 mA), set at start | none (cci0-1-default-state, cci@ac15000) | as K15 | none, input low | same as Sony's start-up setting |
| 116 | CCI_I2C1_SCL | Cameras | none (cci_i2c_scl1, 2 mA), set at start | none (cci0-1-default-state, cci@ac15000) | as K15 | none, input low | same as Sony's start-up setting |
| 117 | CCI_I2C2_SDA | Cameras | none (cci_i2c_sda2, 2 mA), set at start | none (cci1-0-default-state, cci@ac16000) | as K15 | none, input low | same as Sony's start-up setting |
| 118 | CCI_I2C2_SCL | Cameras | none (cci_i2c_scl2, 2 mA), set at start | none (cci1-0-default-state, cci@ac16000) | as K15 | none, input low | same as Sony's start-up setting |
| 119 | DEBUG_GPIO0 | Service, debug, hardware version | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 | pull-down, input low | live: same as Sony's start-up setting |
| 120 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 | pull-down, input low | live: same as Sony's start-up setting |
| 121 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), node not used by anything; Qualcomm's files: none (aux1_pcm_clk_active); none (tdm1_clk_active); none (i2s1_sck_active) | not described | as K15 | pull-down, input low | live: not among the states of Qualcomm's files; check by hand |
| 122 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), node not used by anything; Qualcomm's files: none (aux1_pcm_din_active); none (tdm1_din_active); none (i2s1_sd0_active) | not described | as K15 | pull-down, input low | live: not among the states of Qualcomm's files; check by hand |
| 123 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), node not used by anything; Qualcomm's files: none (aux1_pcm_ws_active); none (tdm1_ws_active); none (i2s1_ws_active) | not described | as K15 | pull-down, input low | live: not among the states of Qualcomm's files; check by hand |
| 124 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: none (aux1_pcm_dout_active); none (tdm1_dout_active); none (i2s1_sd1_active) | not described | as K15 | pull-down, input low | live: same as Sony's start-up setting |
| 125 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 | pull-down, input low | live: same as Sony's start-up setting |
| 126 | HAP_I2S_CLK | Vibration | none (i2s0_sck, 2 mA), set at start; Qualcomm's files: none (aux0_pcm_clk_active); none (tdm0_clk_active); none (i2s0_sck_active) | not described | as K15 | pull-down, input low | live: differs from Sony's start-up setting |
| 127 | HAP_I2S_DOUT | Vibration | none (i2s0_data0, 2 mA), set at start; Qualcomm's files: none (aux0_pcm_din_active); none (tdm0_din_active); none (i2s0_sd0_active) | not described | as K15 | pull-down, input low | live: differs from Sony's start-up setting |
| 128 | HAP_TRG1 | Vibration | none (gpio, 2 mA, output-low), set at start; Qualcomm's files: none (aux0_pcm_dout_active); none (tdm0_dout_active); none (i2s0_sd1_active) | not described | as K15 | none, output low | live: same as one of Qualcomm's states |
| 129 | HAP_I2S_SYNC | Vibration | none (i2s0_ws, 2 mA), set at start; Qualcomm's files: none (aux0_pcm_ws_active); none (tdm0_ws_active); none (i2s0_ws_active) | not described | as K15 | pull-down, input low | live: differs from Sony's start-up setting |
| 130 | UIM1_DATA_1P2 | SIM cards | — | not described | as K15 | none, output low | live: no Sony value in use |
| 131 | UIM1_CLK_1P2 | SIM cards | — | not described | as K15 | none, output low | live: no Sony value in use |
| 132 | UIM1_RESET_1P2 | SIM cards | — | not described | as K15 | none, output low | live: no Sony value in use |
| 133 | DISP_RESET_N | Display | none (gpio, 2 mA, output-low), node not used by anything | none (disp0-reset-n-active-state, panel@0) | as K15 | none, output high | no Sony value in use |
| 134 | UIM2_DATA_1P8 | SIM cards | — | not described | as K15 | none, output low | live: no Sony value in use |
| 135 | UIM2_CLK_1P8 | SIM cards | — | not described | as K15 | none, output low | live: no Sony value in use |
| 136 | UIM2_RESET_1P8 | SIM cards | — | not described | as K15 | none, output low | live: no Sony value in use |
| 137 | RF_LCD_ID_EN | Display | none (gpio, 2 mA, output-low), set at start | not described | as K15 | none, output high | live: same as Sony's start-up setting |
| 138 | SM_RFFE0_CLK | Mobile radio (the modem drives it) | — | not described | as K15 | pull-down, input low | live: no Sony value in use |
| 139 | SM_RFFE0_DATA | Mobile radio (the modem drives it) | — | not described | as K15 | pull-down, input low | live: no Sony value in use |
| 140 | SM_RFFE1_CLK | Mobile radio (the modem drives it) | — | not described | as K15 | pull-down, input low | live: no Sony value in use |
| 141 | SM_RFFE1_DATA | Mobile radio (the modem drives it) | — | not described | as K15 | pull-down, input low | live: no Sony value in use |
| 142 | SM_RFFE2_CLK | Mobile radio (the modem drives it) | — | not described | as K15 | pull-down, input low | live: no Sony value in use |
| 143 | SM_RFFE2_DATA | Mobile radio (the modem drives it) | — | not described | as K15 | pull-down, input low | live: no Sony value in use |
| 144 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 | none, output low | live: differs from Sony's start-up setting |
| 145 | HMT_AS_EN | Wi-Fi | — | not described | as K15 | none, output low | live: no Sony value in use |
| 146 | LAA_RX_EN | Mobile radio (the modem drives it) | — | not described | as K15 | none, output low | live: no Sony value in use |
| 147 | PA_MUTING | Mobile radio (the modem drives it) | — | not described | as K15 | none, output low | live: no Sony value in use |
| 148 | WLAN_COEX_UART1_RX | Wi-Fi | — | not described | as K15 | none, input high | live: no Sony value in use |
| 149 | WLAN_COEX_UART1_TX | Wi-Fi | — | not described | as K15 | pull-up, output low | live: no Sony value in use |
| 150 | GNSS_ELNA_EN0 | Mobile radio (the modem drives it) | — | not described | as K15 | pull-down, input low | live: no Sony value in use |
| 151 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 | pull-down, input low | live: same as Sony's start-up setting |
| 152 | WCD_USBSW_RESET | Headphone socket's switch | — | not described | as K15 | none, output low | live: no Sony value in use |
| 153 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 | pull-down, input low | live: same as Sony's start-up setting |
| 154 | SDR_GNSS_SYNC | Mobile radio (the modem drives it) | — | not described | as K15 | pull-up, output high | live: no Sony value in use |
| 155 | NFC_COLD_RST | NFC, and the eSIM behind it | none (gpio, 2 mA, output-low), set at start | not described | as K15 | pull-down, input low | live: held low by a pull-down where Sony drives low |
| 156 | SDR_QLINK0_L_REQ | Mobile radio (the modem drives it) | — | not described | as K15 | none, input low | live: no Sony value in use |
| 157 | SDR_QLINK0_L_EN | Mobile radio (the modem drives it) | — | not described | as K15 | none, output low | live: no Sony value in use |
| 158 | SDR_WMSS_RESET_N | Mobile radio (the modem drives it) | — | not described | as K15 | pull-down, output low | live: no Sony value in use |
| 159 | SDR_QLINK0_B_REQ | Mobile radio (the modem drives it) | — | not described | as K15 | none, input low | live: no Sony value in use |
| 160 | SDR_QLINK0_B_EN | Mobile radio (the modem drives it) | — | not described | as K15 | none, output low | live: no Sony value in use |
| 161 | TS_RESET_N | Touch screen | none (gpio, 2 mA, output-low), node not used by anything; Qualcomm's files: pull-up (ts_active); none (ts_release) | none (ts-reset-default-state, touchscreen@28) | as K15 | none, output high | same as one of Qualcomm's states |
| 162 | TS_INT_N | Touch screen | none (gpio, 2 mA, input-enable), node not used by anything; Qualcomm's files: pull-up (ts_active); none (ts_release) | none (ts-int-default-state, touchscreen@28) | as K15 | none, input high | same as one of Qualcomm's states |
| 163 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 | pull-down, input low | live: same as Sony's start-up setting |
| 164 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 | pull-down, input low | live: same as Sony's start-up setting |
| 165 | WCD_SWR_TX_CLK | Sound codec and microphones | — | not described | as K15 | held by the sensor island, not ours to set | — |
| 166 | WCD_SWR_TX_DATA0 | Sound codec and microphones | — | not described | as K15 | held by the sensor island, not ours to set | — |
| 167 | WCD_SWR_TX_DATA1 | Sound codec and microphones | — | not described | as K15 | held by the sensor island, not ours to set | — |
| 168 | WCD_SWR_RX_CLK | Sound codec and microphones | — | not described | as K15 | held by the sensor island, not ours to set | — |
| 169 | WCD_SWR_RX_DATA0 | Sound codec and microphones | — | not described | as K15 | held by the sensor island, not ours to set | — |
| 170 | WCD_SWR_RX_DATA1 | Sound codec and microphones | — | not described | as K15 | held by the sensor island, not ours to set | — |
| 171 | SM_DMIC1_CLK | Sound codec and microphones | — | not described | as K15 | held by the sensor island, not ours to set | — |
| 175 | SPK_AMP_I2S_CLK | Speakers | — | not described | as K15 | held by the sensor island, not ours to set | — |
| 176 | SPK_AMP_I2S_WS | Speakers | — | not described | as K15 | held by the sensor island, not ours to set | — |
| 177 | SM_DMIC3_CLK | Sound codec and microphones | — | not described | as K15 | held by the sensor island, not ours to set | — |
| 178 | SM_DMIC3_DATA | Sound codec and microphones | — | not described | as K15 | held by the sensor island, not ours to set | — |
| 179 | WCD_SWR_TX_DATA2 | Sound codec and microphones | — | not described | as K15 | held by the sensor island, not ours to set | — |
| 180 | SPK_AMP_I2S_ASP_DIN | Speakers | — | not described | as K15 | held by the sensor island, not ours to set | — |
| 181 | SPK_AMP_I2S_ASP_DOUT | Speakers | — | not described | as K15 | held by the sensor island, not ours to set | — |
| 182 | SPK_AMP_INT_N | Speakers | none (gpio, 2 mA, input-enable), used by cs35l45@30 | none (spk-amp-int-n-state, speaker-amp@30) | as K15 | none, input high | same |
| 183 | SPK_AMP_RESET_N | Speakers | none (gpio, 2 mA, output-low), used by cs35l45@30 | none (spk-amp-reset-n-state, speaker-amp@30) | as K15 | none, output high | same |
| 184 | HMT_WLAN_BT_SLIMBUS_CLK | Bluetooth | — | not described | as K15 | held by the sensor island, not ours to set | — |
| 185 | HMT_WLAN_BT_SLIMBUS_DAT0 | Bluetooth | — | not described | as K15 | held by the sensor island, not ours to set | — |
| 186 | NC | Not connected | — | not described | as K15 | held by the sensor island, not ours to set | — |
| 187 | BLE_OOB_WAKEUP | Bluetooth | — | not described | as K15 | held by the sensor island, not ours to set | — |
| 188 | OIS_TELE_I2C_SDA | Cameras | not stated (gpio), set at start | not described | as K15 | none, input low | live: differs from Sony's start-up setting |
| 189 | OIS_TELE_I2C_SCL | Cameras | not stated (gpio), set at start | not described | as K15 | none, input low | live: differs from Sony's start-up setting |
| 190 | MAG_I2C_SDA | Sensors (the sensor processor runs them) | — | not described | as K15 | held by the sensor island, not ours to set | — |
| 191 | MAG_I2C_SCL | Sensors (the sensor processor runs them) | — | not described | as K15 | held by the sensor island, not ours to set | — |
| 192 | IMU_SPI_MISO | Sensors (the sensor processor runs them) | — | not described | as K15 | held by the sensor island, not ours to set | — |
| 193 | IMU_SPI_MOSI | Sensors (the sensor processor runs them) | — | not described | as K15 | held by the sensor island, not ours to set | — |
| 194 | IMU_SPI_CLK | Sensors (the sensor processor runs them) | — | not described | as K15 | held by the sensor island, not ours to set | — |
| 195 | IMU_SPI_CS_N | Sensors (the sensor processor runs them) | — | not described | as K15 | held by the sensor island, not ours to set | — |
| 196 | SENSOR_I2C_SDA | Sensors (the sensor processor runs them) | — | not described | as K15 | held by the sensor island, not ours to set | — |
| 197 | SENSOR_I2C_SCL | Sensors (the sensor processor runs them) | — | not described | as K15 | held by the sensor island, not ours to set | — |
| 198 | NC | Not connected | — | not described | as K15 | held by the sensor island, not ours to set | — |
| 199 | NC | Not connected | — | not described | as K15 | held by the sensor island, not ours to set | — |
| 200 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 | held by the sensor island, not ours to set | — |
| 201 | OIS_ENABLE_TELE | Cameras | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 | held by the sensor island, not ours to set | — |
| 202 | HMT_BLE_UART_TX | Bluetooth | — | not described | as K15 | held by the sensor island, not ours to set | — |
| 203 | HMT_BLE_UART_RX | Bluetooth | — | not described | as K15 | held by the sensor island, not ours to set | — |
| 204 | HMT_HOST_SOL_OUT | Wi-Fi | — | not described | as K15 | held by the sensor island, not ours to set | — |
| 205 | HMT_WLAN_SOL_IN | Wi-Fi | — | not described | as K15 | held by the sensor island, not ours to set | — |
| 206 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: pull-up (qupv3_hub_i2c8_sda_active) | not described | as K15 | held by the sensor island, not ours to set | — |
| 207 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start; Qualcomm's files: pull-up (qupv3_hub_i2c8_scl_active) | not described | as K15 | held by the sensor island, not ours to set | — |
| 208 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 | held by the sensor island, not ours to set | — |
| 209 | NC | Not connected | pull-down (gpio, 2 mA, input-enable), set at start | not described | as K15 | held by the sensor island, not ours to set | — |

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

| Rail | Sony's name | Function | Sony (V) | Our name | Ours (V) | K15a drafts | Live on the phone (V) | Verdict |
|---|---|---|---|---|---|---|---|---|
| bobb1 | pm_humu_bob1 | sound codec; fingerprint reader; feeds other rails | 3.4 to 3.96 [phone's file] | vreg_bob1 | 3.4 to 3.96 |  | 3.416, in use (5) | same |
| bobb2 | pm_humu_bob2 | feeds other rails | 2.704 to 3.008 (starts at 2.72) | vreg_bob2 | 2.704 to 3.008 |  | 3, not in use | same |
| ldob1 | pm_humu_l1 | main camera (camera gyro) | 1.8 | vreg_l1b_1p8 | 1.8 |  | 1.8, not in use | same |
| ldob2 | pm_humu_l2 | no user named in either tree | 3.3 [phone's file] | vreg_l2b_3p3 | 3.296 |  | 3.296, not in use | within one 8 mV step of Sony's |
| ldob4 | pm_humu_l4 | touch screen | 1.8 [phone's file] | — | not in our tree |  |  | — |
| ldob5 | pm_humu_l5 | USB | 3.104 | vreg_l5b_3p1 | 3.104 |  | 3.104, in use (1) | same |
| ldob6 | pm_humu_l6 | no user named in either tree | 1.8 to 3.008 | vreg_l6b_1p8 | 1.8 to 3.008 |  | 1.8, not in use | same |
| ldob7 | pm_humu_l7 | no user named in either tree | 1.8 to 3.008 | vreg_l7b_1p8 | 1.8 to 3.008 |  | 1.8, not in use | same |
| ldob8 | pm_humu_l8 | microSD | 1.8 to 3.008 | vreg_l8b_1p8 | 1.8 to 3.008 |  | 1.8, in use (1) | same |
| ldob9 | pm_humu_l9 | microSD | 2.96 to 3.008 | vreg_l9b_3p0 | 2.96 to 3.008 |  | 3, in use (1) | same |
| ldob10 | pm_humu_l10 | no user named in either tree | 1.8; switched off in the phone's file [phone's file] | — | not in our tree |  |  | — |
| ldob11 | pm_humu_l11 | no user named in either tree | 1.2; switched off in the phone's file [phone's file] | — | not in our tree |  |  | — |
| ldob12 | pm_humu_l12 | display | 1.8 | vreg_l12b_1p8 | 1.8 |  | 1.8, in use (1) | same |
| ldob13 | pm_humu_l13 | display | 3 | vreg_l13b_3p0 | 3 |  | 3, in use (1) | same |
| ldob14 | pm_humu_l14 | touch screen | 3.3 [phone's file] | vreg_l14b_3p3 | 3.296 |  | 3.296, not in use | within one 8 mV step of Sony's |
| ldob15 | pm_humu_l15 | sound codec; Wi-Fi; Bluetooth; USB | 1.8 | vreg_l15b_1p8 | 1.8 |  | 1.8, in use (6) | same |
| ldob16 | pm_humu_l16 | no user named in either tree | 2.8 | vreg_l16b_2p8 | 2.8 |  | 2.8, not in use | same |
| ldob17 | pm_humu_l17 | internal storage | 2.504 | vreg_l17b_2p5 | 2.504 |  | 2.504, not in use | same |
| ldoc1 | pm_v6c_l1 | internal storage | 1.1 to 1.2 (starts at 1.2) | vreg_l1c_1p2 | 1.2 |  | 1.2, in use (1) | ours narrower, inside Sony's limits |
| ldoc2 | pm_v6c_l2 | no user named in either tree | 1.2 | — | not in our tree |  |  | — |
| ldoc3 | pm_v6c_l3 | Wi-Fi; Bluetooth; sound codec; internal storage | 1.2 | vreg_l3c_1p2 | 1.2 |  | 1.2, in use (1) | same |
| smpc1 | pm_v6c_s1 | Wi-Fi; Bluetooth; internal storage; feeds other rails | 1.224 to 1.348 (starts at 1.256) | vreg_s1c_1p2 | 1.256 to 1.348 |  | 1.256, in use (4) | ours narrower, inside Sony's limits |
| smpc2 | pm_v6c_s2 | Wi-Fi | 0.5 to 1.036 (starts at 0.852) | vreg_s2c_0p8 | 0.852 to 1.036 |  | 0.852, in use (1) | ours narrower, inside Sony's limits |
| smpc3 | pm_v6c_s3 | Wi-Fi; Bluetooth; feeds other rails | 0.904 to 1.064 (starts at 0.976) | vreg_s3c_0p9 | 0.976 to 1.064 |  | 0.976, in use (3) | ours narrower, inside Sony's limits |
| smpc4 | pm_v6c_s4 | no user named in either tree | 1.2 to 1.28 (starts at 1.224) | vreg_s4c_1p2 | 1.2 to 1.28 |  | 1.2, not in use | same |
| smpc5 | pm_v6c_s5 | no user named in either tree | 0.3 to 0.9 (starts at 0.752) | vreg_s5c_0p7 | 0.3 to 0.9 |  | 0.3, not in use | same |
| smpc6 | pm_v6c_s6 | Wi-Fi; Bluetooth; feeds other rails | 1.856 to 2 | vreg_s6c_1p8 | 1.856 to 2 |  | 1.856, in use (3) | same |
| ldod1 | pm_v6d_l1 | internal storage | 0.88 to 0.92 (starts at 0.912) | vreg_l1d_0p88 | 0.88 to 0.92 |  | 0.88, not in use | same |
| ldod3 | pm_v6d_l3 | no user named in either tree | 0.8 to 0.9 (starts at 0.832) | — | not in our tree |  |  | — |
| ldoe2 | pm_v6e_l2 | no user named in either tree | 0.864 to 0.972 (starts at 0.904) | — | not in our tree |  |  | — |
| ldoe3 | pm_v6e_l3 | no user named in either tree | 0.88 to 0.92 | vreg_l3e_0p9 | 0.88 to 0.92 |  | 0.88, not in use | same |
| ldog1 | pm_v6g_l1 | no user named in either tree | 0.912 to 0.92 | vreg_l1g_0p91 | 0.912 to 0.92 |  | 0.912, not in use | same |
| ldog2 | pm_v6g_l2 | display | 1.7 [phone's file] | vreg_l2g_1p7 | 1.704 |  | 1.704, not in use | within one 8 mV step of Sony's |
| ldog3 | pm_v6g_l3 | USB | 0.88 to 0.912 | vreg_l3g_0p91 | 0.88 to 0.912 | 0.88 to 0.912, high-power only | 0.88, in use (1) | same |
| smpg3 | pm_v6g_s3 | no user named in either tree | 1 to 1.1 (starts at 1.08) | — | not in our tree |  |  | — |
| ldoi1 | pm_v8_l1 | internal storage; USB; Wi-Fi's link; display | 0.88 to 0.912 | vreg_l1i_0p88 | 0.88 to 0.912 | 0.88 to 0.912, high-power only | 0.88, in use (3) | same |
| ldoi2 | pm_v8_l2 | no user named in either tree | 0.88 to 0.912 | vreg_l2i_0p88 | 0.88 to 0.912 |  | 0.88, not in use | same |
| ldoi3 | pm_v8_l3 | internal storage; USB; Wi-Fi's link; display | 1.2 | vreg_l3i_1p2 | 1.2 | 1.2, high-power only | 1.2, in use (4) | same |
| smpi4 | pm_v8_s4 | Wi-Fi | 0.3 to 1.004 (starts at 0.852) | vreg_s4i_0p85 | 0.852 to 1.004 |  | 0.852, in use (1) | ours narrower, inside Sony's limits |
| smpi5 | pm_v8_s5 | no user named in either tree | 0.3 to 0.7 (starts at 0.5) | — | not in our tree |  |  | — |
| ldok1 | pmr_nalojr_l1 | no user named in either tree | 0.4 to 0.92 (starts at 0.856) | — | not in our tree |  |  | — |
| ldok2 | pmr_nalojr_l2 | no user named in either tree | 0.912 | — | not in our tree |  |  | — |
| ldok3 | pmr_nalojr_l3 | no user named in either tree | 1.2 | — | not in our tree |  |  | — |
| ldok4 | pmr_nalojr_l4 | no user named in either tree | 1.2 | — | not in our tree |  |  | — |
| ldok5 | pmr_nalojr_l5 | no user named in either tree | 0.952 to 0.976 | — | not in our tree |  |  | — |
| ldok6 | pmr_nalojr_l6 | Wi-Fi; Bluetooth | 1.776 to 1.86 | — | not in our tree |  |  | — |
| ldok7 | pmr_nalojr_l7 | no user named in either tree | 0.8 | — | not in our tree |  |  | — |
| ldom1 | pm8010m_l1 | main camera (sensor core) | 0.87 [phone's file] | vreg_l1m_1p1 | 1.104 | 0.872, may drop to low-power | 1.104, not in use | OUTSIDE Sony's limits; within one step with K15a |
| ldom2 | pm8010m_l2 | front camera (sensor core) | 1.05 [phone's file] | vreg_l2m_1p056 | 1.056 |  | 1.056, not in use | within one 8 mV step of Sony's |
| ldom3 | pm8010m_l3 | front camera (sensor analogue) | 2.8 [phone's file] | vreg_l3m_2p8 | 2.8 |  | 2.8, not in use | same |
| ldom4 | pm8010m_l4 | no user named in either tree | 2.8; switched off in the phone's file [phone's file] | — | not in our tree |  |  | — |
| ldom5 | pm8010m_l5 | rear camera 3 (second sensor analogue) | 1.8 [phone's file] | vreg_l5m_1p8 | 1.8 |  | 1.8, not in use | same |
| ldom6 | pm8010m_l6 | rear camera 3 (sensor analogue) | 2.8 [phone's file] | vreg_l6m_2p8 | 2.8 |  | 2.8, not in use | same |
| ldom7 | pm8010m_l7 | no user named in either tree | 2.96; switched off in the phone's file [phone's file] | — | not in our tree |  |  | — |
| ldon1 | pm8010n_l1 | rear camera 1 (sensor core) | 0.81 [phone's file] | vreg_l1n_1p1 | 1.104 | 0.816, may drop to low-power | 1.104, not in use | OUTSIDE Sony's limits; within one step with K15a |
| ldon2 | pm8010n_l2 | rear camera 1 (second sensor core) | 0.9 [phone's file] | vreg_l2n_1p056 | 1.056 | 0.904, may drop to low-power | 1.056, not in use | OUTSIDE Sony's limits; within one step with K15a |
| ldon3 | pm8010n_l3 | rear camera 1 (focus motor) | 2.8 [phone's file] | vreg_l3n_1p8 | 1.8 | 2.8, high-power only | 1.8, not in use | OUTSIDE Sony's limits; same with K15a |
| ldon4 | pm8010n_l4 | rear camera 1 (second focus motor) | 2.8 [phone's file] | vreg_l4n_1p8 | 1.8 | 2.8, high-power only | 1.8, not in use | OUTSIDE Sony's limits; same with K15a |
| ldon5 | pm8010n_l5 | rear camera 1 (second stabiliser) | 2.8 [phone's file] | vreg_l5n_2p8 | 2.8 |  | 2.8, not in use | same |
| ldon6 | pm8010n_l6 | rear camera 1 (stabiliser) | 2.8 [phone's file] | vreg_l6n_2p8 | 2.8 |  | 2.8, not in use | same |
| ldon7 | pm8010n_l7 | no user named in either tree | 3.304; switched off in the phone's file [phone's file] | — | not in our tree |  |  | — |
| cx.lvl | pm_v8_s8_level |  | level-controlled | — | not in our tree |  |  | a power domain under mainline, not a rail; not compared |
| ebi.lvl | pm_v6g_s4_level |  | level-controlled | — | not in our tree |  |  | a power domain under mainline, not a rail; not compared |
| gfx.lvl | pm_v6d_s5_level |  | level-controlled | — | not in our tree |  |  | a power domain under mainline, not a rail; not compared |
| lcx.lvl | pm_v6d_s4_level |  | level-controlled | — | not in our tree |  |  | a power domain under mainline, not a rail; not compared |
| lmx.lvl | pm_v6d_l2_level |  | level-controlled | — | not in our tree |  |  | a power domain under mainline, not a rail; not compared |
| mmcx.lvl | pm_v8_s1_level |  | level-controlled | — | not in our tree |  |  | a power domain under mainline, not a rail; not compared |
| mss.lvl | pm_v6g_s5_level |  | level-controlled | — | not in our tree |  |  | a power domain under mainline, not a rail; not compared |
| mx.lvl | pm_v8_s3_level |  | level-controlled | — | not in our tree |  |  | a power domain under mainline, not a rail; not compared |
| mxc.lvl | pm_v6d_s3_level |  | level-controlled | — | not in our tree |  |  | a power domain under mainline, not a rail; not compared |
| nsp.lvl | pm_v8_s6_level |  | level-controlled | — | not in our tree |  |  | a power domain under mainline, not a rail; not compared |
| nsp2.lvl | pm_v6g_s1_level |  | level-controlled | — | not in our tree |  |  | a power domain under mainline, not a rail; not compared |
