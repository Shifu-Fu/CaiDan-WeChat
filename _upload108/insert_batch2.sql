INSERT INTO custom_dishes (owner_id,name,image_url,category,price,ingredients)
SELECT 'batch_import_20261127', t->>'n', t->>'u', t->>'c', (t->>'p')::numeric, ''
FROM jsonb_array_elements('[
{"n":"炸红薯条","u":"https://yourimageshare.com/ib/OPtCIYJw1p.png","c":"热菜","p":22},
{"n":"炸骨肉相连","u":"https://yourimageshare.com/ib/vcp8Pim0hC.png","c":"热菜","p":22},
{"n":"炸鸡薯条拼盘","u":"https://yourimageshare.com/ib/NN7Xh9Fku6.png","c":"热菜","p":22},
{"n":"烤鸡","u":"https://yourimageshare.com/ib/hukyEJm2zW.png","c":"热菜","p":22},
{"n":"烤鸡架","u":"https://yourimageshare.com/ib/YGRNib9b7l.png","c":"热菜","p":22},
{"n":"烧麦","u":"https://yourimageshare.com/ib/ueJHvkyThB.png","c":"热菜","p":22},
{"n":"煎培根","u":"https://yourimageshare.com/ib/FwXxqVsZ45.png","c":"热菜","p":22},
{"n":"煎鸡蛋","u":"https://yourimageshare.com/ib/D8DjPphbAT.png","c":"热菜","p":22},
{"n":"牛排煎蛋","u":"https://yourimageshare.com/ib/jpn6bxrP5v.png","c":"热菜","p":22},
{"n":"猪头肉","u":"https://yourimageshare.com/ib/xKlW8ALZCJ.png","c":"热菜","p":22},
{"n":"玉米豆角炖排骨","u":"https://yourimageshare.com/ib/3KkkWOPsT0.png","c":"热菜","p":22},
{"n":"生日蛋糕","u":"https://yourimageshare.com/ib/7VrkPYNhNR.png","c":"主食","p":16},
{"n":"生菜沙拉","u":"https://yourimageshare.com/ib/3TrtGFFNR3.png","c":"凉菜","p":12},
{"n":"番茄土豆炖牛肉","u":"https://yourimageshare.com/ib/zbxQF5ZgAf.png","c":"热菜","p":22},
{"n":"番茄土豆香肠炖虾","u":"https://yourimageshare.com/ib/7ZvaVhtkKN.png","c":"热菜","p":22},
{"n":"番茄意面","u":"https://yourimageshare.com/ib/GbCqRhpPQo.png","c":"主食","p":16},
{"n":"番茄生菜沙拉","u":"https://yourimageshare.com/ib/85GbI7Mx1Y.png","c":"凉菜","p":12},
{"n":"番茄蛋花汤","u":"https://yourimageshare.com/ib/rsw0TkDNoW.png","c":"汤羹","p":18},
{"n":"白菜木耳炒胡萝卜","u":"https://yourimageshare.com/ib/UJKZnLjzs8.png","c":"热菜","p":22},
{"n":"糖醋排骨","u":"https://yourimageshare.com/ib/CA9FHkietI.png","c":"热菜","p":22},
{"n":"红烧牛肉面","u":"https://yourimageshare.com/ib/HWm9oS0ALh.png","c":"主食","p":16},
{"n":"红烧籽兔","u":"https://yourimageshare.com/ib/AU4cIF2TlJ.png","c":"热菜","p":22},
{"n":"红烧肘子","u":"https://yourimageshare.com/ib/wZsKjZ2GgY.png","c":"热菜","p":22},
{"n":"红烧鸡翅","u":"https://yourimageshare.com/ib/VUiZEbOMUR.png","c":"热菜","p":22},
{"n":"红糖开花馒头","u":"https://yourimageshare.com/ib/qJca7VC8uZ.png","c":"热菜","p":22},
{"n":"耗油空心菜","u":"https://yourimageshare.com/ib/zIpgZT99ai.png","c":"热菜","p":22},
{"n":"肉丝炒面","u":"https://yourimageshare.com/ib/lm3PBuTMMq.png","c":"主食","p":16}
]'::jsonb) AS t
RETURNING id