INSERT INTO custom_dishes (owner_id,name,image_url,category,price,ingredients)
SELECT 'batch_import_20261127', t->>'n', t->>'u', t->>'c', (t->>'p')::numeric, ''
FROM jsonb_array_elements('[
{"n":"酸菜粉丝炒肉丝","u":"https://yourimageshare.com/ib/CmGbOqzBEy.png","c":"热菜","p":22},
{"n":"酸菜鱼","u":"https://yourimageshare.com/ib/jRgZUO5zEK.png","c":"热菜","p":22},
{"n":"金钱蛋","u":"https://yourimageshare.com/ib/rMewltYEPP.png","c":"热菜","p":22},
{"n":"银耳红枣汤","u":"https://yourimageshare.com/ib/kup50v4bdB.png","c":"汤羹","p":18},
{"n":"青椒土豆炒虾","u":"https://yourimageshare.com/ib/qOJWk1a1OG.png","c":"热菜","p":22},
{"n":"青红椒炒肉","u":"https://yourimageshare.com/ib/ykxoUpFKLW.png","c":"热菜","p":22},
{"n":"青菜蛋花汤","u":"https://yourimageshare.com/ib/lVpYe9QGTp.png","c":"汤羹","p":18},
{"n":"青菜鸡蛋面","u":"https://yourimageshare.com/ib/M9968WPs2W.png","c":"主食","p":16},
{"n":"面包诱惑","u":"https://yourimageshare.com/ib/293LcyXOQ3.png","c":"主食","p":16},
{"n":"韭菜炒香干","u":"https://yourimageshare.com/ib/8VCQjN38Gd.png","c":"热菜","p":22},
{"n":"韭菜炒鸡蛋","u":"https://yourimageshare.com/ib/wMEXnxJdsz.png","c":"热菜","p":22},
{"n":"韭菜鸡蛋饼","u":"https://yourimageshare.com/ib/FVvdTAcjWG.png","c":"主食","p":16},
{"n":"饺子","u":"https://yourimageshare.com/ib/VQfg12Av4h.png","c":"主食","p":16},
{"n":"香煎三文鱼","u":"https://yourimageshare.com/ib/TmoN4pKeQz.png","c":"热菜","p":22},
{"n":"香煎鱼排","u":"https://yourimageshare.com/ib/JcwK9i7fXU.png","c":"热菜","p":22},
{"n":"香煎龙利鱼","u":"https://yourimageshare.com/ib/oYLT0p8LE6.png","c":"热菜","p":22},
{"n":"香菇鸡块","u":"https://yourimageshare.com/ib/R2wqH2QFAt.png","c":"热菜","p":22},
{"n":"鱼香肉丝","u":"https://yourimageshare.com/ib/g4YUU9Gj0t.png","c":"热菜","p":22},
{"n":"鸡蛋酱","u":"https://yourimageshare.com/ib/popVudFarG.png","c":"热菜","p":22},
{"n":"鸡蛋饼","u":"https://yourimageshare.com/ib/KS3ZKiBrYg.png","c":"主食","p":16},
{"n":"麻辣小龙虾","u":"https://yourimageshare.com/ib/pMxTWZN4bj.png","c":"热菜","p":22},
{"n":"黄桃罐头","u":"https://yourimageshare.com/ib/xX3vYexWOq.png","c":"热菜","p":22},
{"n":"黄瓜干豆腐","u":"https://yourimageshare.com/ib/Ek1ZSWpSwl.png","c":"热菜","p":22},
{"n":"黄瓜拌牛肉","u":"https://yourimageshare.com/ib/Y5vvMfsPi9.png","c":"凉菜","p":12},
{"n":"黄瓜鸡蛋拌拉皮 .","u":"https://yourimageshare.com/ib/sGivKhnlFg.png","c":"凉菜","p":12},
{"n":"黄瓜鸡蛋拌拉皮","u":"https://yourimageshare.com/ib/bKn4EzsLL2.png","c":"凉菜","p":12},
{"n":"龙虾面","u":"https://yourimageshare.com/ib/xEz7GySH0g.png","c":"主食","p":16}
]'::jsonb) AS t
RETURNING id