-------------------------------------------------------------------------------
-- Title      : HW wrapper for design "bnet_concentrator"
-- Project    : Benes network-based concentrator
-------------------------------------------------------------------------------
-- File       : bnet_concentrator_wrapper.vhd
-- Author     : Wojciech Zabołotny  <wzab@wzab.nasz.dom>
-- Company    : 
-- Created    : 2023-01-23
-- Last update: 2023-09-24
-- Platform   : 
-- Standard   : VHDL'93/02
-------------------------------------------------------------------------------
-- Description: Hardware wrapper for the scalable concentrator (now with 16 inputs/outputs)
--
--              Development of this core is partially supported by the
--              European Union's Horizon 2020 research and innovation programme
--              under grant agreement No 871072.
-------------------------------------------------------------------------------
-- Copyright (c) 2023
-- License    : Dual GPL/BSD
-------------------------------------------------------------------------------
-- Revisions  :
-- Date        Version  Author  Description
-- 2023-01-23  1.0      wzab    Created
-------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
library work;
use work.bnet_pkg.all;
-------------------------------------------------------------------------------

entity bnet_concentrator_wrapper is
  generic (
    INSETSIZE : integer := 16;
    DTASIZE   : integer := 1024);
  port (
    -- Input of data 
    din    : in  std_logic_vector(DTASIZE-1 downto 0);
    empty  : in  std_logic;
    rd     : out std_logic;
    dout   : out std_logic_vector(511 downto 0);
    do_val : out std_logic;
    rst_i  : in  std_logic;
    run    : in  std_logic;
    clk2_i : in  std_logic);

end entity bnet_concentrator_wrapper;

-------------------------------------------------------------------------------

architecture rtl of bnet_concentrator_wrapper is

  -- component ports
  signal data_i         : BNET_INPUT_ARR_T(INSETSIZE-1 downto 0)  := (others => (payload => (others => '0'), valid => '0'));
  signal dav_o          : std_logic;
  signal data_o         : BNET_OUTPUT_ARR_T(INSETSIZE-1 downto 0);

  signal rst_sync, rst_sync0 : std_logic;
  signal run_sync, run_sync0  : std_logic;

  attribute ASYNC_REG                                             : string;
  attribute ASYNC_REG of rst_sync, rst_sync0, run_sync, run_sync0 : signal is "TRUE";

begin  -- architecture rtl

  -- Translate inputs do data_gen
  -- We must consider that the asymmetric-width FIFO
  -- stores data on the most significant bits first!
  di1 : process(din) is
  begin  -- process
    if run_sync = '1' and empty = '0' then
      rd <= '1';
      for i in 0 to INSETSIZE-1 loop
        data_i(i).payload(31 downto 0) <= unsigned(din(DTASIZE-32*i-1 downto DTASIZE-32*i-32));
        data_i(i).valid               <= din(DTASIZE-32*INSETSIZE-32+i);
      end loop;  -- i
    else
      rd       <= '0';
      data_i <= (others => (payload => (others => '0'), valid => '0'));
    end if;
  end process;

  -- synchronize run and reset flags
  syn : process (clk2_i, rst_i) is
  begin  -- process syn
    if rst_i = '1' then                 -- asynchronous reset (active high)
      rst_sync0 <= '1';
      run_sync0 <= '0';
      rst_sync <= '1';
      run_sync <= '0';
    elsif clk2_i'event and clk2_i = '1' then  -- rising clock edge
      rst_sync  <= rst_sync0;
      run_sync  <= run_sync0;
      rst_sync0 <= rst_i;
      run_sync0 <= run;
    end if;
  end process syn;

  -- Translate inputs do data_gen
  do1 : process(data_o) is
  begin  -- process
    for i in 0 to 15 loop
      dout(i*32+31 downto i*32) <= std_logic_vector(data_o(i));
    end loop;  -- i
  end process;
  do_val <= dav_o;

  -- component instantiation
  DUT : entity work.bnet_concentrator
    port map (
      clk  => clk2_i,
      rst_p  => rst_sync,
      data_i => data_i,
      dav_o  => dav_o,
      data_o => data_o);

end architecture rtl;

