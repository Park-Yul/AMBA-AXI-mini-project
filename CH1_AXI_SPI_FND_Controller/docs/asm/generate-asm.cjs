const fs = require('fs');
const path = require('path');
const esc = s => String(s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;').replace(/"/g,'&quot;');
function diagram(name) {
 const cells = [], nodes = {}; let ei=0;
 function node(id,label,x,y,w,h,type='state') {
  nodes[id]={x,y,w,h};
  const types={state:'rounded=0;fillColor=#dae8fc;',action:'rounded=1;arcSize=30;fillColor=#d5e8d4;',decision:'rhombus;fillColor=#ffffff;',text:'text;strokeColor=none;fillColor=none;',dot:'ellipse;fillColor=#000000;'};
  cells.push(`<mxCell id="${id}" value="${esc(label).replace(/\n/g,'&lt;br&gt;')}" style="${types[type]}whiteSpace=wrap;html=1;strokeColor=#000000;strokeWidth=3;fontFamily=Arial;fontStyle=1;fontSize=18;align=center;verticalAlign=middle;spacing=10;" vertex="1" parent="1"><mxGeometry x="${x}" y="${y}" width="${w}" height="${h}" as="geometry"/></mxCell>`);
 }
 function edge(a,b,label='',side='bottom',entry='top',points=[]) {
  const anchors={bottom:[.5,1],top:[.5,0],left:[0,.5],right:[1,.5]}; const p=anchors[side], q=anchors[entry];
  cells.push(`<mxCell id="e${++ei}" value="${esc(label)}" style="edgeStyle=orthogonalEdgeStyle;rounded=0;html=1;strokeColor=#000000;strokeWidth=3;endArrow=block;endFill=1;fontSize=18;fontFamily=Arial;fontStyle=1;labelBackgroundColor=#ffffff;exitX=${p[0]};exitY=${p[1]};entryX=${q[0]};entryY=${q[1]};" edge="1" source="${a}" target="${b}" parent="1"><mxGeometry relative="1" as="geometry">${points.length?'<Array as="points">'+points.map(([x,y])=>`<mxPoint x="${x}" y="${y}"/>`).join('')+'</Array>':''}</mxGeometry></mxCell>`);
 }
 function save(){
 const xml=`<mxfile host="app.diagrams.net"><diagram name="${name}"><mxGraphModel page="0" pageScale="1" background="#ffffff" adaptiveColors="auto"><root><mxCell id="0"/><mxCell id="1" parent="0"/>${cells.join('')}</root></mxGraphModel></diagram></mxfile>`;
 fs.writeFileSync(path.join(__dirname,name+'.drawio'),xml);
 // Structural repair/validation: escaped attribute values, unique IDs, valid parents.
 const ids=[...xml.matchAll(/<mxCell id="([^"]+)"/g)].map(m=>m[1]);
 if(new Set(ids).size!==ids.length || /<mxCell id="1" parent="1"/.test(xml)) throw Error('Invalid graph');
 }
 return {node,edge,save};
}
{
 const {node:n,edge:e,save}=diagram('spi-master-asm');
 n('reset','',650,20,20,20,'dot');
 n('resetedge','negedge i_rst_n',700,10,230,40,'text');
 n('resetlabel','ASYNC RESET\nr_state <= IDLE; r_busy <= 0; r_done <= 0\nr_sclk <= 0; r_mosi <= 1; r_ss_n <= 1\nr_tx_shift_reg <= 0; r_rx_shift_reg <= 0\nr_bit_cnt <= 0; r_step <= 0\nr_rx_data <= 0; r_clk_div <= 0',1580,1180,560,180,'text');
 n('idle','IDLE\nr_busy <= 0; r_done <= 0\nr_sclk <= 0; r_mosi <= 1; r_ss_n <= 1',430,90,460,120);
 n('startq','i_start?',540,260,240,100,'decision');
 n('load','r_state <= START\nr_busy <= 1; r_ss_n <= 0\nr_tx_shift_reg <= i_tx_data\nr_bit_cnt <= 0; r_step <= 0\nr_clk_div <= i_clk_div',430,410,460,150,'action');
 n('start','START\nr_state <= DATA\nr_mosi <= r_tx_shift_reg[7]\nr_tx_shift_reg <= {r_tx_shift_reg[6:0], 1\'b0}',430,620,460,140);
 n('data','DATA',430,820,460,65);
 n('tick','r_half_tick?',540,945,240,100,'decision');
 n('toggle','r_sclk <= ~r_sclk',430,1100,460,65,'action');
 n('step','r_step == 0?',540,1220,240,100,'decision');
 n('rx','r_rx_shift_reg <=\n{r_rx_shift_reg[6:0], i_miso}\nr_step <= 1',40,1215,390,110,'action');
 n('step0','r_step <= 0',920,1235,370,65,'action');
 n('bits','r_bit_cnt < 7?',985,1360,240,100,'decision');
 n('tx','r_mosi <= r_tx_shift_reg[7]\nr_tx_shift_reg <=\n{r_tx_shift_reg[6:0], 1\'b0}\nr_bit_cnt <= r_bit_cnt + 1',920,1520,390,130,'action');
 n('finish','r_state <= STOP\nr_rx_data <= r_rx_shift_reg\nr_bit_cnt <= 0',430,1520,460,110,'action');
 n('stop','STOP\nr_state <= IDLE; r_done <= 1\nr_sclk <= 0; r_mosi <= 1\nr_ss_n <= 1; r_step <= 0',430,1740,460,135);
 e('reset','idle');e('idle','startq');e('startq','idle','0','left','left',[[340,310],[340,150]]);e('startq','load','1');e('load','start');e('start','data');e('data','tick');
 e('tick','data','0','left','left',[[330,995],[330,850]]);e('tick','toggle','1');e('toggle','step');e('step','rx','1','left','right');e('rx','data','','top','left',[[235,850]]);
 e('step','step0','0','right','left');e('step0','bits');e('bits','tx','1');e('tx','data','','right','right',[[1380,1585],[1380,850]]);
 e('bits','finish','0','left','top',[[660,1410]]);e('finish','stop');e('stop','idle','','right','right',[[1500,1805],[1500,150]]);
 n('tickaux','posedge i_clk / parallel NBA\nif r_state == DATA:\n  if r_half_tick_cnt == r_clk_div:\n    r_half_tick <= 1\n    r_half_tick_cnt <= 0\n  else:\n    r_half_tick <= 0\n    r_half_tick_cnt <= r_half_tick_cnt + 1\nelse:\n  r_half_tick <= 0; r_half_tick_cnt <= 0\nReset: both <= 0',1580,90,560,330,'action');
 n('syncaux','posedge i_clk / parallel NBA\nr_miso_z <= i_miso\nr_miso_zz <= r_miso_z\nReset: both <= 1',1580,470,560,140,'action');
 n('assign','CONTINUOUS ASSIGN\no_rx_data = r_rx_data; o_busy = r_busy\no_done = r_done; o_sclk = r_sclk\no_mosi = r_mosi; o_ss_n = r_ss_n',1580,660,560,150,'text');
 n('legend','<= : NON-BLOCKING (NBA)\nProcedural blocking (=): NONE\nFSM: posedge i_clk\nUnassigned registers: HOLD\nRHS / decisions: pre-edge values\nSame-register NBA: last executed wins\ndefault: r_state <= IDLE',1580,880,560,230,'text');
 save();
}
{
 const {node:n,edge:e,save}=diagram('spi-slave-asm');
 n('reset','',650,20,20,20,'dot');
 n('resetedge','negedge i_rst_n',700,10,230,40,'text');
 n('resetlabel','ASYNC RESET\nr_state <= IDLE; r_done <= 0; r_miso <= 1\nr_tx_shift_reg <= 0; r_rx_shift_reg <= 0\nr_bit_cnt <= 0; r_rx_data <= 0',1580,980,560,150,'text');
 n('idle','IDLE\nr_done <= 0; r_miso <= 1',430,90,460,100);
 n('ss','!r_ss_n_zz?',540,250,240,100,'decision');
 n('load','r_state <= START\nr_tx_shift_reg <= i_tx_data\nr_bit_cnt <= 0',430,410,460,110,'action');
 n('start','START\nr_state <= DATA\nr_miso <= r_tx_shift_reg[7]\nr_tx_shift_reg <= {r_tx_shift_reg[6:0], 1\'b0}',430,580,460,140);
 n('data','DATA',430,790,460,65);
 n('rise','w_sclk_edge_rise?',520,915,280,115,'decision');
 n('rx','r_rx_shift_reg <=\n{r_rx_shift_reg[6:0], r_mosi_zz}',40,920,390,100,'action');
 n('fall','w_sclk_edge_fall?',520,1100,280,115,'decision');
 n('bits','r_bit_cnt < 7?',540,1280,240,100,'decision');
 n('tx','r_miso <= r_tx_shift_reg[7]\nr_tx_shift_reg <=\n{r_tx_shift_reg[6:0], 1\'b0}\nr_bit_cnt <= r_bit_cnt + 1',920,1270,410,135,'action');
 n('finish','r_state <= STOP\nr_rx_data <= r_rx_shift_reg',430,1460,460,90,'action');
 n('stop','STOP\nr_state <= IDLE\nr_done <= 1; r_miso <= 1',430,1620,460,110);
 e('reset','idle');e('idle','ss');e('ss','idle','0','left','left',[[340,300],[340,140]]);e('ss','load','1');e('load','start');e('start','data');e('data','rise');
 e('rise','rx','1','left','right');e('rx','data','','top','left',[[235,822.5]]);e('rise','fall','0');e('fall','data','0','left','left',[[15,1157.5],[15,822.5]]);e('fall','bits','1');
 e('bits','tx','1','right','left');e('tx','data','','right','right',[[1400,1337],[1400,822]]);e('bits','finish','0');e('finish','stop');e('stop','idle','','right','right',[[1500,1675],[1500,140]]);
 n('syncaux','posedge i_clk / parallel NBA\nr_sclk_z <= i_sclk\nr_sclk_zz <= r_sclk_z\nr_mosi_z <= i_mosi\nr_mosi_zz <= r_mosi_z\nr_ss_n_z <= i_ss_n\nr_ss_n_zz <= r_ss_n_z\nReset: SCLK pair <= 0\nMOSI / SS pairs <= 1',1580,90,560,270,'action');
 n('assign','CONTINUOUS ASSIGN\nw_sclk_edge_rise = r_sclk_z & ~r_sclk_zz\nw_sclk_edge_fall = ~r_sclk_z & r_sclk_zz\no_rx_data = r_rx_data\no_done = r_done; o_miso = r_miso',1580,430,560,190,'text');
 n('legend','<= : NON-BLOCKING (NBA)\nProcedural blocking (=): NONE\nFSM: posedge i_clk\nUnassigned registers: HOLD\nRHS / decisions: pre-edge values\ndefault: r_state <= IDLE',1580,700,560,210,'text');
 save();
}
