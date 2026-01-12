library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use ieee.numeric_std.all;

entity arithmetic_unit is
    Generic (
        WIDTH : natural := 16
    );
    
    Port (
        data_fr1, data_fr2 : in STD_LOGIC_VECTOR (WIDTH-1 downto 0);
        we_data_fr1, we_data_fr2, clk, rst : in STD_LOGIC;
        add_res, mul_res : out STD_LOGIC_VECTOR (WIDTH-1 downto 0)
    );
end arithmetic_unit;

architecture Behavioral of arithmetic_unit is

signal data1, data2, mull, addd : signed (WIDTH-1 downto 0);
signal add_res_in : signed (WIDTH downto 0);
signal mul_res_in : signed ((2*WIDTH)-1 downto 0);

begin

input_ff : process (clk) begin
    if (rising_edge(clk)) then
        if (rst = '1') then
            data1 <= (others => '0');
            data2 <= (others => '0');
        else
            if (we_data_fr1 = '1') then
                data1 <= signed(data_fr1);
            end if;
            if (we_data_fr2 = '1') then
                data2 <= signed(data_fr2);
            end if;
        end if;
    end if;    
end process;

output_ff : process (clk) begin
    if (rising_edge(clk)) then
        if (rst = '1') then
            add_res <= (others => '0');
            mul_res <= (others => '0');
        else
            add_res <= std_logic_vector(addd);
            mul_res <= std_logic_vector(mull);
        end if;
    end if;
end process;

overflow_round_mult: process (mul_res_in) begin
    if (mul_res_in(31 downto 8) > to_signed(32767,24)) then
        mull <= x"7FFF";
    elsif (mul_res_in(31 downto 8) < to_signed(-32768,24)) then
        mull <= x"8000";
    else
        mull <= mul_res_in(23 downto 8);
    end if;
end process;

overflow_add: process (add_res_in, data1, data2) begin
    addd <= add_res_in(WIDTH-1 downto 0);
    if (data1(WIDTH-1) = data2(WIDTH-1) and add_res_in(WIDTH-1) /= data1(WIDTH-1)) then
        if (add_res_in(WIDTH) = '1') then
            addd <= x"8000";
        elsif (add_res_in(WIDTH) = '0') then
            addd <= x"7FFF";
        end if;
    end if;
end process;
    
-- sčítání
add_res_in <= resize(data1, WIDTH+1) + data2;

-- násobení
mul_res_in <= data1 * data2;

end Behavioral;
