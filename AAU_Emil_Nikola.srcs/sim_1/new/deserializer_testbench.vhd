----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 24.09.2025 12:19:14
-- Design Name: 
-- Module Name: testbench_klopny_obvod - Behavioral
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

entity deserializer_testbench is
-- empty
end deserializer_testbench;

architecture testbench of deserializer_testbench is

constant c_CLK_PER : time := 10ns;
constant WIDTH : natural :=8;

signal shift_en_d, reset_d, clk, stream : std_logic;
signal out_data : std_logic_vector(WIDTH-1 downto 0) := "00000000";   

begin
-- instance of component
ds : entity work.deserializer(Behavioral)
    generic map (
    WIDTH => WIDTH)
    
    port map (
    -- dut => bench
      clk => clk,
      shift_en => shift_en_d,
      rst => reset_d,
      stream => stream,
      data => out_data); 

--clock generator
clk_gen : process
    begin
        clk <= '0';
        wait for c_CLK_PER/2;
        clk <= '1';
        wait for c_CLK_PER/2;
    end process;

--stimuli process
stimuli : process begin

    reset_d <= '1';
    stream <= '1';
    shift_en_d <= '1';     
    wait for 1*c_CLK_PER;
    reset_d <= '0'; 
    wait for 20*c_CLK_PER;
    
    wait;
end process;

end testbench;

