-------------------------------------------------------------------------------
-- Title      : Scalable concentrator based on the baseline network with
--              reversed outputs
-- Project    : 
-------------------------------------------------------------------------------
-- File       : bnet_concentrator.vhd
-- Author     : Wojciech Zabołotny  <wzab01@gmail.com>
-- Company    : 
-- Created    : 2023-04-20
-- Last update: 2023-09-23
-- Platform   : 
-- Standard   : VHDL'93/02
-------------------------------------------------------------------------------
-- Description:
-- This code is significantly based on the code written
-- by Marek Gumiński and available at:
-- https://gitlab.com/WZabISE/concentrator/-/blob/main/hdl/benes_concentrator.vhd
-- License    : Dual GPL/BSD
-------------------------------------------------------------------------------
-- Copyright (c) 2023 
-------------------------------------------------------------------------------
-- Revisions  :
-- Date        Version  Author  Description
-- 2023-04-20  1.0      wzab    Created
-------------------------------------------------------------------------------
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;               -- for type conversions

library work;
use work.bnet_def_pkg.all;
use work.bnet_pkg.all;


entity bnet_concentrator is

  port (
    data_i : in  BNET_INPUT_ARR_CT;
    dav_o  : out std_logic;
    data_o : out BNET_OUTPUT_ARR_CT;
    clk    : in  std_logic;
    rst_p  : in  std_logic);

end entity bnet_concentrator;

architecture rtl of bnet_concentrator is

  -- In the implementation of the architecture I heavily base on
  -- the results of analysis of the limited Beneš network
  -- (in fact the baseline network with bit-reversed order of outputs)
  -- described in https://doi.org/10.3390/electronics12061437
  --
  -- Number of inputs, switches and layers is defined in
  -- bnet_pkg.vhd

  -- We create the matrix of signals connecting the switches.
  --
  --constant bnet_routing : bnet_routing_t := f_net_routing;

  signal targets : bnet_target_arr_t;

  subtype BNET_LAYER_T is BNET_SWITCH_DATA_T(C_BNET_NINPUTS-1 downto 0);
  type BNET_CONNECTIONS_T is array (C_BNET_NLAYERS downto 0) of BNET_LAYER_T;
  signal bnet_data      : BNET_CONNECTIONS_T;
  -- We should consider creating the delay line for configuration signals...
  signal occupancy      : unsigned(NR_WIDTH-1 downto 0)              := (others => '0');
  signal next_occupancy : unsigned(NR_WIDTH-1 downto 0)              := (others => '0');
  signal is_valid       : std_logic;
  signal is_filled      : std_logic;
  signal is_filled_s    : std_logic;
  signal valid          : std_logic_vector((2**NR_WIDTH)-1 downto 0) := (others => '0');
  signal out_valid      : std_logic_vector((2**NR_WIDTH)-1 downto 0);
  signal aux_valid      : std_logic_vector((2**NR_WIDTH)-1 downto 0);
  signal out_r, aux_r   : BNET_OUTPUT_ARR_T(C_BNET_NINPUTS-1 downto 0);

begin  -- architecture rtl


  -- Find the targets, calculate the next occupancy, out and aux strobes.
  bnet_find_target_1 : entity work.bnet_find_target
    port map (
      occupancy      => occupancy,
      valid          => valid,
      out_valid      => out_valid,
      aux_valid      => aux_valid,
      is_filled      => is_filled,
      next_occupancy => next_occupancy,
      targets        => targets,
      clk            => clk);

  -- Connecting the inputs and the valid signal
  g_oc : for i in 0 to C_BNET_NINPUTS-1 generate
    valid(i) <= data_i(i).valid;
    bnet_data(0)(i) <= (
      valid     => out_valid(i),
      aux       => aux_valid(i),
      target    => targets(i),
      is_filled => is_filled,
      payload   => data_i(i).payload);
  end generate g_oc;

  -- We generate the matrix of switches
  -- Iterate over layers
  g_l : for lay in 0 to C_BNET_NLAYERS-1 generate
    -- Iterate over switches per layer
    g_s : for sw in 0 to C_BNET_SWITCHES_PER_LAYER-1 generate
      -- Instantiate switches with the appropriate (precalculated)
      -- connection pattern
      cs_1 : entity work.concentrator_switch
        generic map (
          layer      => lay,
          registered => REGISTERED(lay))
        port map (
          clk_i     => clk,
          data_i(0) => bnet_data(lay)(2*sw),
          data_i(1) => bnet_data(lay)(2*sw+1),
          data_o(0) => bnet_data(lay+1)(bnet_next_input(lay+1, 2*sw)),
          data_o(1) => bnet_data(lay+1)(bnet_next_input(lay+1, 2*sw+1))
          );
    end generate g_s;
  end generate g_l;
  -- Connect the outputs using the "reverse bit" order.
  -- For previous layers I have identified the rule for interconnection that is
  -- described (for 16x16 network) in file layer_interconnections.txt

  -- Process handling the outputs...
  regs_sp : process (clk)
  begin
    if (rising_edge(clk)) then
      if rst_p = '1' then
        aux_r     <= (others => C_PAYLOAD_EMPTY);
        out_r     <= (others => C_PAYLOAD_EMPTY);
        data_o    <= (others => C_PAYLOAD_EMPTY);
        dav_o     <= '0';
        occupancy <= (others => '0');
      else
        occupancy   <= next_occupancy;
        is_filled_s <= bnet_data(NR_WIDTH)(0).is_filled;
        dav_o       <= is_filled_s;
        if is_filled_s = '1' then
          out_r  <= aux_r;
          aux_r  <= (others => C_PAYLOAD_EMPTY);
          data_o <= out_r;
        end if;
        for i in 0 to C_BNET_NINPUTS-1 loop
          if bnet_data(NR_WIDTH)(i).valid = '1' then
            if bnet_data(NR_WIDTH)(i).aux = '1' then
              aux_r(i) <= bnet_data(NR_WIDTH)(i).payload;
            else
              out_r(i) <= bnet_data(NR_WIDTH)(i).payload;
            end if;
          end if;
        end loop;
      end if;
    end if;
  end process regs_sp;

-- Additionally it is necessary to handle the optional delays in the layers...
-- Maybe they should be instantiated in the layers themselves, so that
-- the switch selectors are delayed together with the data.
end architecture rtl;
