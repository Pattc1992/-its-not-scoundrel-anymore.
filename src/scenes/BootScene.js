import Phaser from 'phaser';

const C = { bg:0x171914, panel:0x24271e, deep:0x1b1e18, gold:0xc6a45c, dim:0x806b40, green:0x435d43, paper:0xe6dcc2, muted:0xb8b09d, red:0x8e4940 };
const rand=(a,b)=>Math.floor(Math.random()*(b-a+1))+a;
const clamp=(v,a,b)=>Math.max(a,Math.min(b,v));

export class BootScene extends Phaser.Scene {
  constructor(){ super('BootScene'); this.musicEnabled=false; this.helpOpen=false; this.startRun(); }
  startRun(){
    this.room=1; this.hp=50; this.maxHp=50; this.weapon=null; this.bagWeapons=[null,null]; this.bagItems=[null,null,null,null];
    this.enemies=[]; this.phase='foes'; this.reward=null; this.message='Draw the room foes to begin.'; this.gameOver=false;
    this.tutorialSeen=false;
  }
  create(){
    this.cameras.main.setBackgroundColor(C.bg);
    this.drawFrame(); this.scale.on('resize',()=>this.drawFrame());
  }
  drawFrame(){
    this.children.removeAll(true);
    const g=this.add.graphics();
    const txt=(x,y,s,size=18,color=C.paper,origin=.5,bold=false)=>this.add.text(x,y,s,{fontFamily:'Arial, sans-serif',fontSize:size+'px',color:'#'+color.toString(16).padStart(6,'0'),fontStyle:bold?'bold':'normal',align:'center',wordWrap:{width:590},lineSpacing:6}).setOrigin(origin,.5);
    g.fillStyle(C.bg,1).fillRect(0,0,720,1280);
    g.lineStyle(3,C.gold,1).strokeRoundedRect(18,18,684,1244,16);
    g.lineStyle(1,C.dim,1).strokeRoundedRect(27,27,666,1226,13);
    txt(360,62,'SPILT WINE',38,C.gold,.5,true);
    txt(360,105,'THE DUNGEON',14,C.muted);
    this.button(54,135,180,48,'HELP',()=>{this.helpOpen=!this.helpOpen;this.drawFrame();});
    this.button(270,135,180,48,this.musicEnabled?'MUSIC: ON':'MUSIC: OFF',()=>{this.musicEnabled=!this.musicEnabled;this.drawFrame();});
    this.button(486,135,180,48,'RESTART',()=>{this.startRun();this.drawFrame();});
    this.panel(g,42,205,636,105,'DUNGEON STATUS');
    txt(360,258,'ROOM '+this.room+' / 20     •     '+(this.gameOver?'RUN ENDED':this.phase.toUpperCase()),23,C.paper,.5,true);
    this.panel(g,42,330,636,380,'ENCOUNTER');
    if(this.enemies.length){
      const count=this.enemies.length, cardW=count===1?220:180, gap=18, total=count*cardW+(count-1)*gap, left=(720-total)/2;
      this.enemies.forEach((e,i)=>{
        const x=left+i*(cardW+gap);
        this.card(g,x,400,cardW,230,'FOE '+(i+1),e.name,e.hp+' HP  •  '+e.atk+' ATK',e.dead);
        if(!e.dead) this.button(x+10,650,cardW-20,42,'ATTACK',()=>this.attack(i));
      });
    } else {
      this.card(g,250,425,220,190,'FOE DECK','Awaiting draw','Tap DRAW FOES below');
    }
    this.panel(g,42,730,636,190,'PLAYER');
    txt(92,790,'HEALTH',16,C.gold,0,true); txt(92,835,this.hp+' / '+this.maxHp+' HP',28,C.paper,0,true);
    txt(390,790,'EQUIPPED WEAPON',16,C.gold,0,true);
    txt(390,835,this.weapon?this.weapon.name+'  •  '+this.weapon.value+' DMG':'Unarmed  •  2 DMG',20,C.paper,0,true);
    if(this.weapon) txt(390,875,'Durability: '+this.weapon.durability,16,C.muted,0,true);
    this.panel(g,42,940,636,125,'BAG  ·  2 WEAPONS  ·  4 ITEMS');
    for(let i=0;i<6;i++){ const x=62+i*100; this.slot(g,x,982,86,65,i<2?(this.bagWeapons[i]?.name||'WEAPON'):(this.bagItems[i-2]?.name||'ITEM')); }
    this.panel(g,42,1085,636,130,'ROOM ACTION');
    txt(360,1120,this.message,16,C.paper);
    const action=this.gameOver?'RESTART RUN':this.phase==='foes'?'DRAW FOES':this.phase==='reward'?'DRAW REWARD':this.phase==='combat'?'SELECT A FOE TO ATTACK':this.phase==='clear'?'NEXT ROOM':'CONTINUE';
    this.button(170,1150,380,52,action,()=>this.primaryAction());
    if(this.helpOpen) this.overlay('HOW TO PLAY','Draw foes, draw the room reward, then attack each foe. Your weapon loses one durability per attack. A surviving foe counterattacks. Clear the room to continue. Room 1 has one foe; room 2 has two. This is an early playable rules slice; later rooms and vaults are not connected yet.',()=>{this.helpOpen=false;this.drawFrame();});
  }
  panel(g,x,y,w,h,label){g.fillStyle(C.panel,.98).fillRoundedRect(x,y,w,h,10);g.lineStyle(2,C.dim,1).strokeRoundedRect(x,y,w,h,10);this.add.text(x+16,y+12,label,{fontFamily:'Arial',fontSize:'15px',color:'#c6a45c',fontStyle:'bold'});}
  slot(g,x,y,w,h,label){g.fillStyle(C.deep,1).fillRoundedRect(x,y,w,h,7);g.lineStyle(1,C.dim,1).strokeRoundedRect(x,y,w,h,7);this.add.text(x+w/2,y+h/2,label,{fontFamily:'Arial',fontSize:'12px',color:'#b8b09d',align:'center',wordWrap:{width:w-8}}).setOrigin(.5);}
  card(g,x,y,w,h,tag,name,stats,dead=false){g.fillStyle(dead?0x29251f:0x302d24,1).fillRoundedRect(x,y,w,h,10);g.lineStyle(2,C.gold,1).strokeRoundedRect(x,y,w,h,10);this.add.text(x+w/2,y+28,tag,{fontFamily:'Arial',fontSize:'14px',color:'#c6a45c',fontStyle:'bold'}).setOrigin(.5);this.add.text(x+w/2,y+h/2,name,{fontFamily:'Arial',fontSize:'22px',color:'#e6dcc2',fontStyle:'bold',align:'center',wordWrap:{width:w-20}}).setOrigin(.5);this.add.text(x+w/2,y+h-30,dead?'DEFEATED':stats,{fontFamily:'Arial',fontSize:'15px',color:'#b8b09d'}).setOrigin(.5);}
  button(x,y,w,h,label,fn){const g=this.add.graphics();g.fillStyle(C.green,1).fillRoundedRect(x,y,w,h,8);g.lineStyle(2,C.gold,1).strokeRoundedRect(x,y,w,h,8);this.add.text(x+w/2,y+h/2,label,{fontFamily:'Arial',fontSize:'17px',color:'#f1e8d4',fontStyle:'bold'}).setOrigin(.5);this.add.rectangle(x+w/2,y+h/2,w,h,0xffffff,.001).setInteractive().on('pointerdown',fn);}
  primaryAction(){
    if(this.gameOver){this.startRun();this.drawFrame();return;}
    if(this.phase==='foes'){const n=this.room===1?1:2;this.enemies=Array.from({length:n},(_,i)=>({name:['Cave Creature','Dungeon Stalker'][rand(0,1)],hp:rand(2,this.room===1?5:6),maxHp:0,atk:0,dead:false}));this.enemies.forEach(e=>{e.maxHp=e.hp;e.atk=e.hp;});this.phase='reward';this.message='Foes revealed. Draw your room reward.';}
    else if(this.phase==='reward'){this.reward=this.room===1?{name:'Starter Sword',value:rand(6,8)}:this.rollReward();if(this.reward?.value){if(!this.weapon)this.weapon={...this.reward,durability:clamp(Math.round(this.reward.value/2)+1,2,6)};else this.bagWeapons[0]=this.reward;}this.phase='combat';this.message=this.reward?('Reward: '+this.reward.name+'. Choose a foe to attack.'):'No room reward. Choose a foe to attack.';}
    else if(this.phase==='clear'){this.room++;if(this.room>2){this.phase='clear';this.message='Rooms 1–2 slice complete. Further rooms are next.';this.drawFrame();return;}this.enemies=[];this.reward=null;this.phase='foes';this.message='Room '+this.room+': draw the foes.';}
    this.drawFrame();
  }
  rollReward(){const r=rand(0,99);if(r<30)return{name:'Dungeon Weapon',value:rand(4+Math.min(3,Math.floor(this.room/8)),10)};if(r<60)return{name:'Potion',heal:rand(5,11)};if(r<70)return{name:'Mystery',mystery:true};return null;}
  attack(i){
    const e=this.enemies[i];if(!e||e.dead||this.phase!=='combat')return;
    let damage=this.weapon?this.weapon.value:2;
    e.hp=Math.max(0,e.hp-damage);
    if(this.weapon){this.weapon.durability--;if(this.weapon.durability<=0){this.weapon=null;this.message='Your weapon broke. You are now unarmed.';}}
    if(e.hp<=0){e.dead=true;this.message='Foe defeated.';}
    else {this.hp=Math.max(0,this.hp-e.atk);this.message='Foe counterattacks for '+e.atk+' damage.';}
    if(this.hp<=0){this.gameOver=true;this.message='You have fallen. Restart to try again.';}
    else if(this.enemies.every(x=>x.dead)){this.phase='clear';this.message='Room cleared. Continue to the next room.';}
    this.drawFrame();
  }
  overlay(title,body,close){const g=this.add.graphics();g.fillStyle(0x000000,.82).fillRect(0,0,720,1280);g.fillStyle(C.panel,1).fillRoundedRect(62,390,596,480,12);g.lineStyle(3,C.gold,1).strokeRoundedRect(62,390,596,480,12);this.add.text(360,455,title,{fontFamily:'Arial',fontSize:'27px',color:'#c6a45c',fontStyle:'bold'}).setOrigin(.5);this.add.text(105,520,body,{fontFamily:'Arial',fontSize:'19px',color:'#e6dcc2',wordWrap:{width:510},lineSpacing:10}).setOrigin(0,.5);this.button(230,785,260,54,'CLOSE',close);}
}