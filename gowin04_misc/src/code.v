/*

en este proyecto se trabajan con varios IP para reducir la velocidad del reloj a algo observable

*/

module top (output wire clk_out, clkd_out, led);

wire osc_to_pll;

wire div1_2_div2;
wire div2_2_div3;
wire div3_2_div4;
wire div4_2_div5;
wire div5_2_div6;

reg rst = 1'b1;

/////////////////////////////////////////////

Gowin_OSC my_OSC(
        .oscout(osc_to_pll) //output oscout
    ); 


//////////////////////////////////////////////

Gowin_rPLL my_rPLL(
        .clkout(clk_out),     //output clkout
        .clkoutd(clkd_out),   //output clkoutd
        .clkin(osc_to_pll)    //input clkin
    );

//////////////////////////////////////////////
 
Gowin_CLKDIV my_DIV1(
        .clkout(div1_2_div2), //output clkout
        .hclkin(clkd_out),      //input hclkin
        .resetn(rst)          //input resetn
    );

Gowin_CLKDIV my_DIV2(
        .clkout(div2_2_div3), //output clkout
        .hclkin(div1_2_div2), //input hclkin
        .resetn(rst)          //input resetn
    );

Gowin_CLKDIV my_DIV3(
        .clkout(div3_2_div4), //output clkout
        .hclkin(div2_2_div3), //input hclkin
        .resetn(rst)          //input resetn
    );

Gowin_CLKDIV my_DIV4(
        .clkout(div4_2_div5), //output clkout
        .hclkin(div3_2_div4), //input hclkin
        .resetn(rst)          //input resetn
    );

Gowin_CLKDIV my_DIV5(
        .clkout(div5_2_div6), //output clkout
        .hclkin(div4_2_div5), //input hclkin
        .resetn(rst)          //input resetn
    );

Gowin_CLKDIV my_DIV6(
        .clkout(led),         //output clkout
        .hclkin(div5_2_div6), //input hclkin
        .resetn(rst)          //input resetn
    );

endmodule