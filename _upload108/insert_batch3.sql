INSERT INTO custom_dishes (owner_id,name,image_url,category,price,ingredients)
SELECT 'batch_import_20261127', t->>'n', t->>'u', t->>'c', (t->>'p')::numeric, ''
FROM jsonb_array_elements('[
{"n":"肥牛卷","u":"https://yourimageshare.com/ib/ofSdELC9TC.png","c":"热菜","p":22},
{"n":"芝士焗饭.","u":"https://yourimageshare.com/ib/pvzTp78NSJ.png","c":"主食","p":16},
{"n":"芝士焗饭","u":"https://yourimageshare.com/ib/5oKYtzGc4Q.png","c":"主食","p":16},
{"n":"芦笋炒腊肉","u":"https://yourimageshare.com/ib/0K424vRFY6.png","c":"热菜","p":22},
{"n":"芹菜炒牛肉","u":"https://yourimageshare.com/ib/HVDrd0IORR.png","c":"热菜","p":22},
{"n":"芹菜牛肉土豆条","u":"https://yourimageshare.com/ib/l9Fu8Rdvhf.png","c":"热菜","p":22},
{"n":"芹菜金钱蛋","u":"https://yourimageshare.com/ib/IzFduBwGGc.png","c":"热菜","p":22},
{"n":"荷兰豆炒腊肠","u":"https://yourimageshare.com/ib/qaGAzpSedh.png","c":"热菜","p":22},
{"n":"菜花炒肉","u":"https://yourimageshare.com/ib/lYpgxj1yJ5.png","c":"热菜","p":22},
{"n":"蒜苗炒腊肠","u":"https://yourimageshare.com/ib/LPLs4Zzg3M.png","c":"热菜","p":22},
{"n":"蒜苗炒鸡蛋","u":"https://yourimageshare.com/ib/HdJBRiRTOC.png","c":"热菜","p":22},
{"n":"蒜蓉小龙虾","u":"https://yourimageshare.com/ib/1bNr6xqHeI.png","c":"热菜","p":22},
{"n":"蒜蓉炒油麦菜","u":"https://yourimageshare.com/ib/4hZWoQa3bR.png","c":"热菜","p":22},
{"n":"蔬菜沙拉","u":"https://yourimageshare.com/ib/iajDFzaJ1g.png","c":"凉菜","p":12},
{"n":"虫草花炒鸡蛋","u":"https://yourimageshare.com/ib/s6noMhqogM.png","c":"热菜","p":22},
{"n":"虾米蒸蛋羹","u":"https://yourimageshare.com/ib/de2N1jc5LT.png","c":"汤羹","p":18},
{"n":"蛋炒饭","u":"https://yourimageshare.com/ib/HgZVTQEGB2.png","c":"主食","p":16},
{"n":"西兰花炒虾仁","u":"https://yourimageshare.com/ib/JBSqh9RowU.png","c":"热菜","p":22},
{"n":"西红柿炒鸡蛋","u":"https://yourimageshare.com/ib/IYy6feNDPr.png","c":"热菜","p":22},
{"n":"西红柿生菜沙拉","u":"https://yourimageshare.com/ib/77Pa3go8ia.png","c":"凉菜","p":12},
{"n":"西芹炒腰果","u":"https://yourimageshare.com/ib/1XrSzfaE1R.png","c":"热菜","p":22},
{"n":"角瓜炒鸡蛋","u":"https://yourimageshare.com/ib/QiLQuqYwZ1.png","c":"热菜","p":22},
{"n":"豆豉鲮鱼油麦菜","u":"https://yourimageshare.com/ib/kHBAS8dvtv.png","c":"热菜","p":22},
{"n":"辣白菜五花肉","u":"https://yourimageshare.com/ib/zjAUyzNYyc.png","c":"热菜","p":22},
{"n":"部队火锅","u":"https://yourimageshare.com/ib/cfC3fJzOQA.png","c":"热菜","p":22},
{"n":"酱牛肉","u":"https://yourimageshare.com/ib/GuvmMKNIIX.png","c":"热菜","p":22},
{"n":"酸菜火锅","u":"https://yourimageshare.com/ib/ziTOw1L76W.png","c":"热菜","p":22}
]'::jsonb) AS t
RETURNING id