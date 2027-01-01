(() => {
const $ = id => document.getElementById(id);
const districts = [
  {name:"Старый центр",risk:1,bonus:1,desc:"Дорогие сделки"},
  {name:"Спальный район",risk:0,bonus:0,desc:"Много обычных авто"},
  {name:"Промзона",risk:2,bonus:-1,desc:"Дёшево, но с подвохом"},
  {name:"Пригород",risk:1,bonus:0,desc:"Попадаются ухоженные"},
  {name:"Элитный квартал",risk:2,bonus:2,desc:"Высокая цена и риск"}
];
const models=["Лада Самара","Ford Focus","Toyota Corolla","BMW 3 серии","Volkswagen Passat","Renault Logan","Audi A4","Kia Rio"];
const stateDefault=()=>({day:1,money:25000,energy:10,rep:0,district:1,cars:[],event:"Спокойный день",nextId:1});
let state=load();
function load(){try{return JSON.parse(localStorage.getItem("perekup-save"))||stateDefault()}catch{return stateDefault()}}
function save(){localStorage.setItem("perekup-save",JSON.stringify(state))}
const rand=(a,b)=>Math.floor(Math.random()*(b-a+1))+a;
const money=n=>"₽ "+Math.round(n).toLocaleString("ru-RU");
function makeCar(){const d=districts[state.district],level=rand(1,4),base=rand(7000,18000)*(level*.65);const defect=rand(1,100)<=35+d.risk*8;return{id:state.nextId++,name:models[rand(0,models.length-1)],level,price:Math.round(base),value:Math.round(base*rand(125,170)/100),defect,known:false,repaired:false,condition:rand(55,95),district:d.name}}
function render(){
$("day").textContent=state.day;$("money").textContent=money(state.money);$("energy").textContent=state.energy+"/10";$("rep").textContent=state.rep;$("event").textContent=state.event;
$("districts").innerHTML=districts.map((d,i)=>'<button class="district '+(i===state.district?'active':'')+'" data-d="'+i+'"><b>'+d.name+'</b><span>'+d.desc+'</span></button>').join("");
$("districts").querySelectorAll("[data-d]").forEach(b=>b.onclick=()=>{state.district=+b.dataset.d;render()});
$("market").innerHTML=market.map((c,i)=>'<article class="car"><div class="car-top"><div><h3>'+c.name+'</h3><p>'+c.district+' · Уровень '+c.level+'</p></div><b class="price">'+money(c.price)+'</b></div><p>Состояние: '+c.condition+'% · '+(c.known?(c.defect?'Есть скрытый дефект':'Без серьёзных дефектов'):'История не проверена')+'</p><div class="actions"><button data-buy="'+i+'">Купить</button><button class="secondary" data-check="'+i+'">Проверить · 1 энергия</button></div></article>').join("")||'<p class="empty">На рынке тихо. Заверши день, чтобы обновить предложения.</p>';
$("market").querySelectorAll("[data-buy]").forEach(b=>b.onclick=()=>buy(+b.dataset.buy));$("market").querySelectorAll("[data-check]").forEach(b=>b.onclick=()=>check(+b.dataset.check));
$("garage").innerHTML=state.cars.map(c=>'<article class="car"><div class="car-top"><div><h3>'+c.name+'</h3><p>'+c.district+' · Состояние '+c.condition+'%</p></div><b class="price">Оценка '+money(c.value)+'</b></div><p>'+(c.defect&&!c.repaired?'⚠ Скрытый дефект обнаружен': '✓ Готова к продаже')+'</p><div class="actions">'+(!c.repaired?'<button class="secondary" data-fix="'+c.id+'">Ремонт · '+money(Math.round(c.value*.18))+'</button>':'')+'<button data-sell="'+c.id+'">Продать</button></div></article>').join("")||'<div class="empty">Пока пусто. Купи первую машину на рынке.</div>';
$("garage").querySelectorAll("[data-fix]").forEach(b=>b.onclick=()=>repair(+b.dataset.fix));$("garage").querySelectorAll("[data-sell]").forEach(b=>b.onclick=()=>sell(+b.dataset.sell));
save();
}
let market=[];function refresh(){market=Array.from({length:4},makeCar)}
function spend(n){if(state.energy<n){alert("Не хватает энергии. Заверши день.");return false}state.energy-=n;return true}
function buy(i){const c=market[i];if(!c)return;if(!spend(1))return;if(state.money<c.price){alert("Не хватает денег.");state.energy++;return}state.money-=c.price;state.cars.push(c);market.splice(i,1);render()}
function check(i){if(!spend(1))return;market[i].known=true;state.rep++;render()}
function repair(id){const c=state.cars.find(x=>x.id===id),cost=Math.round(c.value*.18);if(!spend(2))return;if(state.money<cost){state.energy+=2;alert("Не хватает денег на ремонт.");return}state.money-=cost;c.repaired=true;c.defect=false;c.value=Math.round(c.value*1.12);c.condition=Math.min(100,c.condition+25);render()}
function sell(id){const i=state.cars.findIndex(x=>x.id===id),c=state.cars[i];if(!c)return;const payout=Math.round(c.value*(c.defect && !c.repaired ? 0.62 : 1)*(0.85+state.rep*.01));state.money+=payout;state.rep++;state.cars.splice(i,1);render()}
function endDay(){state.day++;state.energy=10;const events=["Спокойный день","Спрос на бюджетные авто вырос","Покупатели стали придирчивее","На рынке скидки","Удачный день для продаж"];state.event=events[rand(0,events.length-1)];state.money-=1500;if(state.money<0)state.money=0;refresh();render()}
$("endDay").onclick=endDay;$("newGame").onclick=()=>{if(confirm("Начать новую игру? Текущий прогресс будет удалён.")){state=stateDefault();refresh();render()}};
refresh();render();
})();