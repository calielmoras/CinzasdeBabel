// Exporta mapas e textos para data/*.json
const fs=require('fs'),p=require('path'),D=p.join(__dirname,'../data/');
fs.writeFileSync(D+'levels.json',JSON.stringify(require('./levels.js').FLOORS));
fs.writeFileSync(D+'story.json',JSON.stringify(require('./story.js')));
