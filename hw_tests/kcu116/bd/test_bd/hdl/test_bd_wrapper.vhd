--Copyright 1986-2021 Xilinx, Inc. All Rights Reserved.
----------------------------------------------------------------------------------
--Tool Version: Vivado v.2021.2 (lin64) Build 3367213 Tue Oct 19 02:47:39 MDT 2021
--Date        : Fri Dec  8 01:24:10 2023
--Host        : wzab running 64-bit Debian GNU/Linux trixie/sid
--Command     : generate_target test_bd_wrapper.bd
--Design      : test_bd_wrapper
--Purpose     : IP block netlist
----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
library UNISIM;
use UNISIM.VCOMPONENTS.ALL;
entity test_bd_wrapper is
  port (
    pci_express_x8_rxn : in STD_LOGIC_VECTOR ( 7 downto 0 );
    pci_express_x8_rxp : in STD_LOGIC_VECTOR ( 7 downto 0 );
    pci_express_x8_txn : out STD_LOGIC_VECTOR ( 7 downto 0 );
    pci_express_x8_txp : out STD_LOGIC_VECTOR ( 7 downto 0 );
    pcie_perstn : in STD_LOGIC;
    pcie_refclk_clk_n : in STD_LOGIC;
    pcie_refclk_clk_p : in STD_LOGIC
  );
end test_bd_wrapper;

architecture STRUCTURE of test_bd_wrapper is
  component test_bd is
  port (
    pcie_perstn : in STD_LOGIC;
    pcie_refclk_clk_p : in STD_LOGIC;
    pcie_refclk_clk_n : in STD_LOGIC;
    pci_express_x8_rxn : in STD_LOGIC_VECTOR ( 7 downto 0 );
    pci_express_x8_rxp : in STD_LOGIC_VECTOR ( 7 downto 0 );
    pci_express_x8_txn : out STD_LOGIC_VECTOR ( 7 downto 0 );
    pci_express_x8_txp : out STD_LOGIC_VECTOR ( 7 downto 0 )
  );
  end component test_bd;
begin
test_bd_i: component test_bd
     port map (
      pci_express_x8_rxn(7 downto 0) => pci_express_x8_rxn(7 downto 0),
      pci_express_x8_rxp(7 downto 0) => pci_express_x8_rxp(7 downto 0),
      pci_express_x8_txn(7 downto 0) => pci_express_x8_txn(7 downto 0),
      pci_express_x8_txp(7 downto 0) => pci_express_x8_txp(7 downto 0),
      pcie_perstn => pcie_perstn,
      pcie_refclk_clk_n => pcie_refclk_clk_n,
      pcie_refclk_clk_p => pcie_refclk_clk_p
    );
end STRUCTURE;
