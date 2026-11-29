INSERT INTO custom_dishes (owner_id,name,image_url,category,price,ingredients)
SELECT 'batch_import_20261127', t->>'n', t->>'u', t->>'c', (t->>'p')::numeric, ''
FROM jsonb_array_elements('[
{"n":"关东煮","u":"https://yourimageshare.com/ib/fZB8TWZuvo.png","c":"热菜","p":22},
{"n":"冬瓜丸子汤","u":"https://yourimageshare.com/ib/O4nrjQOOH6.png","c":"汤羹","p":18},
{"n":"冬笋炒肉","u":"https://yourimageshare.com/ib/KYAGOkGsfM.png","c":"热菜","p":22},
{"n":"冰虾","u":"https://yourimageshare.com/ib/5Yx88iqBLS.png","c":"热菜","p":22},
{"n":"卤蛋","u":"https://yourimageshare.com/ib/Lbe0qEI3iw.png","c":"热菜","p":22},
{"n":"口水鸡","u":"https://yourimageshare.com/ib/aIIzNrdZ0c.png","c":"热菜","p":22},
{"n":"可乐鸡翅","u":"https://yourimageshare.com/ib/QhZVrZv8Aa.png","c":"热菜","p":22},
{"n":"咖喱虾","u":"https://yourimageshare.com/ib/43OoIAwzsB.png","c":"热菜","p":22},
{"n":"土豆豆角炖排骨","u":"https://yourimageshare.com/ib/v4bRCNN7Xy.png","c":"热菜","p":22},
{"n":"大头菜炒肉丝","u":"https://yourimageshare.com/ib/DbNfxFUMjk.png","c":"热菜","p":22},
{"n":"家常炒面","u":"https://yourimageshare.com/ib/eNPLRIdXRe.png","c":"主食","p":16},
{"n":"小米糕","u":"https://yourimageshare.com/ib/RFyzMYUlc5.png","c":"主食","p":16},
{"n":"小萝卜蘸酱","u":"https://yourimageshare.com/ib/oRaggpDSjl.png","c":"凉菜","p":12},
{"n":"尖椒干豆腐","u":"https://yourimageshare.com/ib/xFJ2k1AVk6.png","c":"热菜","p":22},
{"n":"手擀面","u":"https://yourimageshare.com/ib/CrIEsxXvmt.png","c":"主食","p":16},
{"n":"披萨","u":"https://yourimageshare.com/ib/Wd0zKoO6ew.png","c":"主食","p":16},
{"n":"排骨汤面","u":"https://yourimageshare.com/ib/OjactYCVLe.png","c":"汤羹","p":18},
{"n":"排骨炒面","u":"https://yourimageshare.com/ib/c2dHwekOmU.png","c":"主食","p":16},
{"n":"杨桃","u":"https://yourimageshare.com/ib/UmE7Zt4XgO.png","c":"水果","p":10},
{"n":"水煮肉片","u":"https://yourimageshare.com/ib/eQWLJJqbqP.png","c":"热菜","p":22},
{"n":"水煮黄蚬子","u":"https://yourimageshare.com/ib/hMxlES9HDn.png","c":"热菜","p":22},
{"n":"油炸大虾","u":"https://yourimageshare.com/ib/rJgdvBSmCi.png","c":"热菜","p":22},
{"n":"油炸小河虾","u":"https://yourimageshare.com/ib/PXSEodbPfb.png","c":"热菜","p":22},
{"n":"油炸小黄鱼","u":"https://yourimageshare.com/ib/OU50mfujqi.png","c":"热菜","p":22},
{"n":"油炸花生米","u":"https://yourimageshare.com/ib/pputl4pXCO.png","c":"热菜","p":22},
{"n":"洋葱炒鸡蛋","u":"https://yourimageshare.com/ib/ou4ByX6LCg.png","c":"热菜","p":22},
{"n":"火锅丸子","u":"https://yourimageshare.com/ib/aSjyjPXdGK.png","c":"热菜","p":22}
]'::jsonb) AS t
RETURNING id