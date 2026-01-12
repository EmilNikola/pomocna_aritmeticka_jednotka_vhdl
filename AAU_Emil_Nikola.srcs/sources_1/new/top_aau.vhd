----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 11.01.2026 20:52:18
-- Design Name: 
-- Module Name: top_aau - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity top_aau is
    Generic ( WIDTH : natural := 16;
              DIRECTION : natural := 0;
              TARGET_TIME : time := 1ms);
              
    Port ( CS_b : in STD_LOGIC;
           SCLK : in STD_LOGIC;
           MISO : out STD_LOGIC;
           MOSI : in STD_LOGIC;
           clk : in STD_LOGIC;
           rst : in STD_LOGIC);
end top_aau;

architecture Structural of top_aau is

signal we_data_fr1, we_data_fr2 : std_logic;
signal add_res, mul_res, data_fr1, data_fr2 : std_logic_vector ((WIDTH-1) downto 0);

signal fr_start, fr_end, fr_err, load_data : std_logic;
signal data_out, data_in : std_logic_vector((WIDTH-1) downto 0);

begin

SPI : entity work.SPInterface(Behavioral)
    port map(
        CS_b => CS_b,
        clk => clk,
        rst => rst,
        SCLK => SCLK,
        MISO => MISO,
        MOSI => MOSI,
        fr_start => fr_start,
        fr_end => fr_end,
        fr_err => fr_err,
        data_out => data_out,
        data_in => data_in,
        load_data => load_data
        );

DATA : entity work.Data_interface(Behavioral)
    port map (
    fr_start => fr_start,
    fr_err => fr_err,
    fr_end => fr_end,
    we_data_fr1 => we_data_fr1,
    we_data_fr2 => we_data_fr2,
    wr_data => load_data,
    rst => rst,
    clk => clk,
    data_out => data_out,
    add_res => add_res,
    mul_res => mul_res,
    data_fr1 => data_fr1,
    data_fr2 => data_fr2,
    data_in => data_in
    );

AU : entity work.arithmetic_unit(Behavioral)
    port map (
    data_fr1 => data_fr1,
    data_fr2 => data_fr2,
    we_data_fr1 => we_data_fr1,
    we_data_fr2 => we_data_fr2,
    clk => clk,
    add_res => add_res,
    mul_res => mul_res,
    rst => rst
    );

end Structural;
