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

entity combined_tb is
-- empty
end combined_tb;

architecture testbench of combined_tb is

constant c_CLK_PER : time := 10ns;
constant SCLK_PER : time := 0.1us;

constant WIDTH : natural := 16;
constant DIRECTION : natural := 0; -- 0 for LSB

constant TARGET_TIME : time := 1ms;

-----------------------------------------------

signal CS_b, SCLK, MISO, MOSI : STD_LOGIC;
signal clk, rst : std_logic;
signal we_data_fr1, we_data_fr2 : std_logic;
signal add_res, mul_res, data_fr1, data_fr2 : std_logic_vector ((WIDTH-1) downto 0);

signal fr_start, fr_end, fr_err, load_data : std_logic;
signal data_out, data_in : std_logic_vector((WIDTH-1) downto 0);

begin
-- instance of component
SPI : entity work.SPInterface(Behavioral)
    generic map (
    WIDTH => WIDTH,
    DIRECTION => DIRECTION)
    
    port map (
    -- dut => bench
        CS_b => CS_b,
        SCLK => SCLK,
        clk => clk,
        rst => rst,
        MISO => MISO,
        MOSI => MOSI,
        fr_start => fr_start,
        fr_end => fr_end,
        fr_err => fr_err,
        load_data => load_data,
        data_out => data_out,
        data_in => data_in);


DATIF : entity work.Data_interface(Behavioral)
    generic map (
    -- dut => bench
    WIDTH => WIDTH,
    CLK_PER => c_CLK_PER,
    TARGET_TIME => TARGET_TIME)
    
    port map (
    fr_start => fr_start,
    fr_err => fr_err,
    fr_end => fr_end,
    we_data_fr1 => we_data_fr1, --out
    we_data_fr2 => we_data_fr2, --out
    wr_data => load_data, --out
    rst => rst,
    clk => clk,
    data_out => data_out, --DC
    add_res => add_res, --DC
    mul_res => mul_res, --DC
    data_fr1 => data_fr1, --DC
    data_fr2 => data_fr2, --DC
    data_in => data_in --DC
    );

    
AU : entity work.arithmetic_unit(Behavioral)
    generic map (
    WIDTH => WIDTH)
       
    port map (
    data_fr1 => data_fr1,
    data_fr2 => data_fr2,
    we_data_fr1 => we_data_fr1,
    we_data_fr2 => we_data_fr2,
    clk => clk,
    add_res => add_res,
    mul_res => mul_res,
    rst => rst);

--clock generator
clk_gen : process
    begin
        clk <= '0';
        wait for c_CLK_PER/2;
        clk <= '1';
        wait for c_CLK_PER/2;
    end process;

sclk_gen : process
    begin
        SCLK <= '0';
        wait for SCLK_PER/2;
        SCLK <= '1';
        wait for SCLK_PER/2;
    end process;
    
whatevs_data_gen : process
    begin
        MOSI <= '1';
        wait for SCLK_PER/3;
        MOSI <= '0';
        wait for SCLK_PER/3;
                MOSI <= '0';
        wait for SCLK_PER/3;
                MOSI <= '0';
        wait for SCLK_PER/3;
                MOSI <= '0';
        wait for SCLK_PER/3;
                MOSI <= '0';
        wait for SCLK_PER/3;
                MOSI <= '0';
        wait for SCLK_PER/3;
    end process;
   
--stimuli process
stimuli : process begin
    -- CS_b, MOSI, load_data a data_in ???,
    
    CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.6us;
        CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.6us;
        CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.6us;
        CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.6us;
        CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.6us;
        CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.6us;
        CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.6us;
        CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.6us;
        CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.6us;
        CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.6us;
        CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.6us;
        CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.6us;
        CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.6us;
        CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.6us;
        CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.6us;
        CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.6us;
        CS_b <= '1';
    wait for 0.1us;
    CS_b <= '0';
    wait for 1.6us;

    
--    wait;
end process;

end testbench;

