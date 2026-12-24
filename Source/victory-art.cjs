const fs=require('fs')
function texture(name,w,h,fn){
 if(process.argv[2] && process.argv[2]!==name)return
 let buf=Buffer.alloc(18+w*h*4);buf[2]=2;buf.writeUInt16LE(w,12);buf.writeUInt16LE(h,14);buf[16]=32;buf[17]=8;
 for(let j=0;j<h;j++)for(let i=0;i<w;i++){
  let c=fn((i+.5)/w,(h-j-.5)/h)
  for(let k=0;k<4;k++)buf[18+4*(j*w+i)+k]=Math.max(0,Math.min(255,c[[2,1,0,3][k]]))
 }
 fs.writeFileSync('UTCompv19za/textures/'+name+'.tga',buf)
}
const {sin,cos,abs,exp,hypot,atan2,pow,PI}=Math
texture('VictoryCrest',256,256,(x,y)=>{
 let u=abs(x-.5),v=y-.5,r=hypot(u,v),t=atan2(u,v)
 let m=0
 for(let j=0;j<13;j++){
  let a=.17+j*.175
  for(let dir of [-1,1]){
   let b=a+dir*.59,dx=u-.387*sin(a),dy=v-.387*cos(a)
   let lx=dx*cos(b)-dy*sin(b)-.05,ly=dx*sin(b)+dy*cos(b)
   if(abs(ly)<.019*(1-(lx/.05)**2))m=Math.max(m,225+29*ly/.019)
  }
 }
 if(abs(r-.387)<.003&&t<2.4)m=155
 if(abs(r-.475)<.0018||abs(r-.485)<.002&&sin(t*74)>0)m=66
 return [255,255,255,m]
})
const masks=fs.readFileSync('Headline.mask')
const {min,max,floor,sqrt}=Math
function mask(x,y){return (masks[(y*1024+x)*4+3]||0)/255}
function sample(x,y){
 let a=mask(x,y),t=(y%128)/128,dist=9,n=0
 if(a>0)for(let j=-7;j<=7;j++)for(let i=-7;i<=7;i++){
  let d=sqrt(i*i+j*j)
  if(d<dist && mask(x+i,y+j)<0.5){dist=d;n=(-j-.55*i)/max(1,d)}
 }
 let bright=t<.46?1-.91*t:.34+.68*(t-.46)/.54
 let g=bright*173+66+25*cos(x*.03)
 if(dist<=6)g=(dist<2?233:173)+100*n
 return [g,g,g,a*255]
}
texture('VictoryTitles',512,256,(x,y)=>{
 let X=floor(x*512)*2,Y=floor(y*256)*2
 let c=[sample(X,Y),sample(X+1,Y),sample(X,Y+1),sample(X+1,Y+1)],alpha=c.reduce((s,p)=>s+p[3],0)
 let v=c.reduce((s,p)=>s+min(255,p[0])*p[3],0)/max(alpha,1)
 return [min(255,v*1.46),min(255,v*1.18),v,alpha/4]
})
texture('VictoryTrim',128,128,(x,y)=>{
 let u=x*128,v=y*128,p=min(u,128-u),q=min(v,128-v)
 let cut=(p+q-17)*.707,d=min(p,q,cut)
 let base=156+54*cos(u*.125+v*.06)+30*cos(u*.25-v*.09)
 if(d<0||d>8)return [0,0,0,0]
 let g=d<1?36:d<2?255:d<5?base+24:d<6?93:d<7?230:30
 return [g,g,g,255]
})
texture('VictoryFlare',64,64,(x,y)=>{
 let u=abs(2*x-1),v=abs(2*y-1),r=hypot(u,v)
 return [255,255,255,255*(exp(-5*r)+exp(-38*u-3*v)+exp(-38*v-3*u)+exp(-35*abs(u-v)-5*r))]
})
texture('VictoryMist',64,64,(x,y)=>[255,255,255,255*min(1,pow(hypot(2*x-1,2*y-1),2))])
texture('VictoryMedal',64,64,(x,y)=>{
 let u=x-.5,v=y-.6,r=hypot(u,v),a=atan2(u,-v)
 if(r>.39){
  if(y<.39 && abs(u)<.32-.4*y && abs(u)>.13-.4*y)return abs(u)+.4*y>.26?[255,220,166,255]:[191,24,25,255]
  return [0,0,0,0]
 }
 let g=158-75*sin(a-.75)+15*sin(50*a)
 if(r<.31)g=r<.17+.064*cos(5*a)?250:114+60*sin(a)
 if(abs(r-.37)<.012||abs(r-.29)<.012)g=255
 return [g*1.35,g,g*.38,255]
})
texture('VictoryBurst',128,128,(x,y)=>{
 let u=x-.5,v=y-.5,r=hypot(u,v),a=atan2(u,v)
 return [255,255,255,246*max(0,1-r*128/49)*(.72+.28*sin(a*26))]
})
