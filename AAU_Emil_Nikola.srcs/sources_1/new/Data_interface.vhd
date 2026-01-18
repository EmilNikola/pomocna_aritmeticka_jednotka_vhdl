library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.STD_LOGIC_UNSIGNED.ALL;

entity Data_interface is
    generic (
           WIDTH : natural := 16;
           CLK_PER : time := 20 ns;
           TARGET_TIME : time := 1 ms);
    
    Port ( 
           fr_start, fr_err, fr_end : in STD_LOGIC;
           we_data_fr1, we_data_fr2, wr_data : out STD_LOGIC;
           data_out, add_res, mul_res : in STD_LOGIC_VECTOR ((WIDTH-1) downto 0);
           data_fr1, data_fr2, data_in : out STD_LOGIC_VECTOR ((WIDTH-1) downto 0);
           rst, clk : in STD_LOGIC);

end Data_interface;

architecture Behavioral of Data_interface is

type state is (wf1, r1, wf2, r2);
signal present_state, next_state : state;
signal en, max : std_logic;
signal counter : std_logic_vector (16 downto 0) := "00000000000000000";
constant COUNT : natural := integer((TARGET_TIME / CLK_PER)-1);
signal result_switch : std_logic;
signal ignore, ignore_next : std_logic;

begin

seq : process (clk, rst) begin
    if rst = '1' then
        present_state <= wf1;
        ignore <= '0';
    elsif (rising_edge(clk)) then
        present_state <= next_state;
        ignore <= ignore_next;
    end if;
end process;

comb : process (present_state, max, fr_start, fr_end, fr_err, ignore) begin
    next_state <= wf1;
    wr_data <= '0';
    we_data_fr1 <= '0';
    we_data_fr2 <= '0';
    en <= '0';
    result_switch <='0';
    ignore_next <= ignore;
    
    case present_state is
        when wf1 =>
            if fr_start = '1' then
                next_state <= r1;
                wr_data <= '1';
            else
                next_state <= wf1;
            end if;
        when r1 =>
            if (fr_end = '1' and fr_err = '1') then
                next_state <= wf2;
                we_data_fr1 <= '1';
                wr_data <= '1';
                result_switch <= '1';
                ignore_next <= '0';
            elsif (fr_end = '1' and fr_err = '0') then
                next_state <= wf1;
                -- chci tady odblokovat ignore???
            else
                next_state <= r1;
            end if;
        when wf2 =>
            en <= '1';
            if fr_start = '1' then
                next_state <= r2;
            elsif max= '1' then
                ignore_next <= '1';
                next_state <= r2;
            else
                next_state <= wf2;
            end if;
        when r2 =>
            if (fr_end = '1' and fr_err = '1') then
                next_state <= wf1;
                we_data_fr2 <= '1';     
            elsif (fr_end = '1' and fr_err = '0') then
                next_state <= wf1;
            else
                next_state <= r2;
            end if;  
    end case;
end process;        

timer : process (clk, rst) begin
    max <= '0';
    if (rising_edge(clk)) then
        if (rst='1') then
            counter <= (others=>'0');
        elsif (en = '0') then
            counter <= (others=>'0');
        elsif (en = '1') then
            counter <= counter + 1;
        end if;
    end if;
    
    if(counter = COUNT) then
        max <= '1';
    end if;
end process;

result : process (result_switch, mul_res, add_res, ignore) begin
    if ignore = '0' then
        case result_switch is
            when '1' =>
                data_in <= mul_res;
            when '0' =>
                data_in <= add_res;
            when others =>
                data_in <= (others=>'0');
        end case;
    else
        data_in <= (others=>'0');
    end if;
end process;

data_fr1 <= data_out;
data_fr2 <= data_out;

end Behavioral;
