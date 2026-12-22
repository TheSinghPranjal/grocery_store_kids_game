"""Single source of truth for products. One line per product:
id | name | price | level | art expression (see tool/art/product_art.py) | tags
Department lines: # deptId | Name | shelfType | unlockLevel | grams | blurb
"""
STORES = {
"grocery": ("""
# produce | Fruits & Vegetables | produce_basket | 1 | 150 | Fresh from the farm.
apple|Red Apple|2|1|apple('red')|fruit
banana|Banana|2|1|banana()|fruit
orange|Orange|2|1|citrus('orange')|fruit
carrot|Carrot|1|1|carrot()|vegetable
tomato|Tomato|2|1|tomato()|vegetable
strawberry|Strawberry|3|1|strawberry()|fruit
green_apple|Green Apple|2|2|apple('sage')|fruit
lemon|Lemon|1|2|citrus('yellow',35,26,-18)|fruit
broccoli|Broccoli|3|2|broccoli()|vegetable
potato|Potato|1|2|potato()|vegetable
cucumber|Cucumber|2|2|cucumber()|vegetable
grapes|Purple Grapes|4|3|grapes('purple')|fruit
green_grapes|Green Grapes|4|3|grapes('sage')|fruit
watermelon|Watermelon|5|3|watermelon()|fruit
corn|Sweetcorn|2|3|corn()|vegetable
onion|Purple Onion|1|3|onion()|vegetable
pineapple|Pineapple|5|4|pineapple()|fruit
pear|Pear|2|4|pear()|fruit
red_pepper|Red Pepper|2|4|pepper('red')|vegetable
yellow_pepper|Yellow Pepper|2|4|pepper('yellow')|vegetable
lettuce|Lettuce|2|4|lettuce()|vegetable
peach|Peach|3|5|peach()|fruit
cherry|Cherries|4|5|cherry()|fruit
pumpkin|Pumpkin|5|5|pumpkin()|vegetable
mushroom|Mushroom|2|5|mushroom()|vegetable
mango|Mango|4|6|mango()|fruit
blueberry|Blueberries|4|6|berries('blue')|fruit
eggplant|Aubergine|3|6|eggplant()|vegetable
peas|Pea Pod|2|6|peas()|vegetable
kiwi|Kiwi|2|7|kiwi()|fruit
coconut|Coconut|5|7|coconut()|fruit
garlic|Garlic|1|7|garlic()|vegetable
radish|Radish|1|7|radish()|vegetable
# dairy | Dairy | fridge | 1 | 400 | Keep it nice and cool.
milk|Milk|3|1|carton('sky','cow')|cold,breakfast
cheese|Cheese|4|1|cheese()|cold
yoghurt|Berry Yoghurt|2|1|tub('pink','berry')|cold,breakfast
butter|Butter|3|2|butter()|cold,baking
eggs|Eggs|4|2|eggs()|cold,baking,breakfast
choc_milk|Chocolate Milk|3|3|carton('tan','choc','brown')|cold
cream|Cream|3|4|jar('white','cow','blue')|cold,baking
peach_yoghurt|Peach Yoghurt|2|4|tub('peach','orange')|cold
oat_drink|Oat Drink|3|5|carton('butter','wheat','green')|cold
soft_cheese|Soft Cheese|4|6|tub('mint','leaf')|cold
lemon_yoghurt|Lemon Yoghurt|2|7|tub('butter','lemon','yellow')|cold
# bread | Bread & Bakery | bakery_counter | 1 | 300 | Baked this morning.
bread|Loaf of Bread|3|1|loaf()|breakfast
sliced_bread|Sliced Bread|3|1|slices()|breakfast
bagel|Bagel|2|2|ring('wood')|breakfast
baguette|Baguette|3|2|baguette()|
sesame_bun|Sesame Bun|2|3|bun()|
wraps|Soft Wraps|3|4|disc('tan',4)|
breadsticks|Breadsticks|3|5|sticks('wood')|snack
crumpets|Crumpets|3|6|disc('wood',2)|breakfast
# snacks | Snacks & Biscuits | grocery_shelf | 1 | 120 | A tasty treat to share.
crisps|Potato Crisps|2|1|bag('yellow','sun')|snack,party
biscuits|Biscuits|3|1|pack('coral','cookie')|snack
popcorn|Popcorn|3|2|popcorn()|snack,party
pretzel|Pretzel|2|2|pretzel()|snack
choc_bar|Chocolate Bar|3|3|bar('purple','star')|snack,sweet
crackers|Crackers|2|3|pack('butter','wheat')|snack
candy|Fruit Candy|1|4|candy('rose')|sweet,party
gummy_bears|Gummy Bears|2|4|gummy()|sweet,party
mixed_nuts|Mixed Nuts|4|5|can('green','nut','gold')|snack
oat_bar|Oat Bar|2|5|bar('sage','wheat','wood')|snack
corn_puffs|Corn Puffs|2|6|bag('coral','corn')|snack
rice_cakes|Rice Cakes|3|7|disc('white',5)|snack
# drinks | Drinks | grocery_shelf | 1 | 500 | Shake it, sip it, share it.
water|Water|1|1|bottle('sky','drop','blue')|drink
orange_juice|Orange Juice|3|1|juice('orange','orange')|drink,breakfast
apple_juice|Apple Juice|3|2|juice('red','apple')|drink
lemonade|Lemonade|2|2|bottle('butter','lemon','green')|drink,party
berry_fizz|Berry Fizz|2|3|can('rose','berry')|drink,party
grape_juice|Grape Juice|3|4|juice('purple','grape')|drink
iced_tea|Iced Tea|3|5|bottle('wood','leaf','yellow')|drink
coconut_water|Coconut Water|3|6|can('mint','coco')|drink
sparkling_water|Sparkling Water|2|7|bottle('mint','bubble','teal')|drink
# frozen | Frozen Food | freezer | 2 | 400 | Brrr! Straight from the freezer.
ice_cream|Berry Ice Cream|4|2|tub('pink','berry','rose')|cold,sweet
ice_lolly|Ice Lolly|2|2|lolly('coral','yellow')|cold,sweet
frozen_peas|Frozen Peas|3|3|bag('green','pea')|cold
frozen_pizza|Frozen Pizza|5|3|flat('red','pizza')|cold
fish_fingers|Fish Fingers|4|4|flat('blue','fish')|cold
frozen_fries|Frozen Fries|3|4|bag('red','fries')|cold
ice_cubes|Ice Cubes|1|5|ices()|cold,party
waffles|Waffles|3|6|waffle()|cold,breakfast
frozen_berries|Frozen Berries|4|7|bag('lav','berry')|cold
# pantry | Packaged Groceries | grocery_shelf | 2 | 500 | A cupboard favourite.
pasta|Pasta|2|2|bag('gold','noodle')|cooking
rice|Rice|3|2|sack('cream','rice','red')|cooking
cereal|Breakfast Cereal|4|2|pack('orange','sun','yellow')|breakfast
flour|Flour|2|3|sack('white','wheat','blue')|baking
sugar|Sugar|2|3|pack('pink','flower')|baking
honey|Honey|4|3|jar('gold','flower','yellow')|breakfast
jam|Strawberry Jam|3|3|jar('red','berry','butter')|breakfast
ketchup|Tomato Ketchup|3|4|bottle('red','tomato','white')|cooking
bean_can|Baked Beans|2|4|can('teal','bean')|cooking
tomato_soup|Tomato Soup|2|4|can('red','tomato')|cooking
peanut_butter|Peanut Butter|4|5|jar('wood','nut','red')|breakfast
oats|Porridge Oats|3|5|can('sky','wheat','tan')|breakfast
olive_oil|Olive Oil|5|6|bottle('sage','olive','dgreen')|cooking
sweetcorn_can|Tinned Corn|2|6|can('yellow','corn')|cooking
noodles|Noodles|2|6|pack('red','noodle','yellow')|cooking
tea|Tea|3|7|flat('sage','cup')|drink
# care | Personal Care | grocery_shelf | 3 | 200 | Clean, fresh and ready to go.
toothbrush|Toothbrush|2|3|brush_tooth('coral')|clean
toothpaste|Toothpaste|2|3|tube('mint','tooth')|clean
soap|Soap|1|3|soap()|clean
shampoo|Shampoo|4|4|pump('lav','flower')|clean
hand_wash|Hand Wash|3|4|pump('mint','bubble','teal')|clean
tissues|Tissues|2|5|tissues()|clean
comb|Comb|1|5|comb()|clean
sun_cream|Sun Cream|4|6|tube('yellow','sun','orange')|clean
bubble_bath|Bubble Bath|4|7|bottle('pink','bubble','purple')|clean
# household | Household | grocery_shelf | 4 | 400 | Handy around the house.
sponge|Sponge|1|4|sponge()|clean
dish_soap|Dish Soap|2|4|bottle('green','lemon','yellow')|clean
toilet_roll|Toilet Roll|2|4|roll()|clean
paper_towel|Kitchen Roll|2|5|roll('white',True)|clean
laundry_powder|Laundry Powder|5|5|pack('blue','bubble')|clean
broom|Broom|4|6|broom()|clean
bucket|Bucket|3|6|bucket()|clean
light_bulb|Light Bulb|2|7|bulb()|home
rubber_gloves|Rubber Gloves|2|7|gloves()|clean
# little_gifts | Toys & Small Gifts | toy_shelf | 5 | 100 | A little surprise.
bubbles|Bubble Mix|2|5|bubbles()|toy,party
pinwheel|Pinwheel|2|5|pinwheel()|toy
yoyo|Yo-yo|3|6|yoyo()|toy
stickers|Sticker Sheet|2|6|stickers()|toy,craft
party_balloon|Party Balloon|1|7|balloon('blue')|party
""", []),
"mini_mart": ("""
# mm_drinks | Cool Drinks | fridge | 3 | 400 | Cold and ready to sip.
slushie|Berry Slushie|3|3|cup('purple','snow','white','red')|cold,drink
hot_cocoa|Hot Cocoa|3|3|cup('brown','heart','choc')|drink
fruit_tea|Fruit Tea|2|4|cup('peach','leaf','green')|drink
# mm_snacks | Quick Snacks | grocery_shelf | 3 | 90 | Grab one and go.
mint_gum|Mint Gum|1|3|gum()|sweet
magazine|Fun Magazine|3|4|magazine()|read
# mm_food | Ready to Eat | bakery_counter | 3 | 250 | Lunch in a hurry.
sandwich|Sandwich|4|3|sandwich()|lunch
cup_noodles|Cup Noodles|2|3|cup('red','noodle','butter')|lunch
hot_dog|Hot Dog|4|4|hotdog()|lunch
rice_ball|Rice Ball|3|5|riceball()|lunch
# mm_essentials | Little Essentials | grocery_shelf | 3 | 150 | Just what you forgot.
batteries|Batteries|3|3|batteries()|home
umbrella|Umbrella|6|3|umbrella()|rain
torch|Torch|5|4|torch()|home
keyring|Heart Keyring|2|4|keyring()|gift
plasters|Sticking Plasters|2|5|flat('peach','heart','red')|clean
""", [("mm_drinks","water milk berry_fizz orange_juice"),("mm_snacks","crisps choc_bar crackers ice_lolly"),("mm_food","bread sliced_bread"),("mm_essentials","toothbrush soap tissues")]),
"bakery": ("""
# bk_bread | Breads | bakery_counter | 4 | 300 | Warm from the oven.
country_loaf|Country Loaf|4|4|loaf('dwood','butter')|bread
braided_bread|Braided Bread|5|4|braid()|bread
cinnamon_swirl|Cinnamon Swirl|3|5|swirl()|bread,sweet
# bk_pastry | Pastries | bakery_counter | 4 | 90 | Flaky, buttery layers.
croissant|Croissant|3|4|croissant()|pastry
choc_pastry|Chocolate Pastry|3|4|pastry()|pastry,sweet
fruit_danish|Fruit Danish|4|5|danish()|pastry
eclair|Eclair|4|6|eclair()|pastry,sweet
# bk_cookies | Cookies | bakery_counter | 4 | 40 | Crunchy outside, soft inside.
choc_cookie|Chocolate Chip Cookie|2|4|cookie()|cookie
ginger_person|Gingerbread Friend|3|5|ginger()|cookie
macarons|Macarons|4|6|macaron()|cookie
cocoa_cookie|Cocoa Cookie|2|7|cookie('choc','white')|cookie
# bk_cakes | Cakes & Cupcakes | bakery_counter | 4 | 350 | Made for a celebration.
pink_cupcake|Pink Cupcake|3|4|cupcake('pink','sky')|cake,party
cocoa_cupcake|Cocoa Cupcake|3|4|cupcake('choc','butter')|cake
muffin|Blueberry Muffin|3|5|muffin()|cake
berry_cake|Berry Cake|10|5|cake('butter','pink')|cake,party
cocoa_cake|Chocolate Cake|10|6|cake('brown','choc','butter')|cake,party
rainbow_cake|Rainbow Cake|12|8|cake('white','white','purple',2)|cake,party
cherry_pie|Cherry Pie|8|7|pie()|cake
# bk_donuts | Doughnuts & Sweets | bakery_counter | 4 | 70 | Sprinkled with smiles.
pink_donut|Pink Doughnut|2|4|ring('wood','pink',('blue','yellow','white'))|donut
choc_donut|Chocolate Doughnut|2|5|ring('wood','choc',('pink','yellow','mint'))|donut
truffles|Chocolate Truffles|5|6|truffle()|chocolate,gift
choc_box|Box of Chocolates|8|7|chocbox()|chocolate,gift
swirl_lolly|Swirly Lollipop|2|6|swirlpop('rose','white')|sweet
""", []),
"toy_store": ("""
# ty_plush | Soft Toys | toy_shelf | 5 | 200 | Ready for a hug.
teddy_bear|Teddy Bear|8|5|teddy()|cuddly
bunny_plush|Bunny Toy|8|5|teddy('white','b','pink')|cuddly
rag_doll|Rag Doll|9|6|doll()|cuddly
# ty_wheels | Things That Go | toy_shelf | 5 | 250 | Vroom, choo and whoosh!
toy_car|Toy Car|5|5|car()|vehicle
toy_train|Toy Train|9|5|train()|vehicle
toy_plane|Toy Plane|8|6|plane()|vehicle
toy_rocket|Toy Rocket|9|7|rocket()|vehicle
blue_car|Blue Racer|5|7|car('blue')|vehicle
# ty_build | Build & Think | toy_shelf | 5 | 500 | For busy little builders.
building_blocks|Building Blocks|7|5|blocks()|build
puzzle|Jigsaw Puzzle|6|5|puzzle()|build
board_game|Board Game|10|6|boardgame()|build
abacus|Counting Frame|7|7|abacus()|learn
robot|Toy Robot|12|8|robot()|build
# ty_play | Outdoor Play | toy_shelf | 5 | 300 | Take it to the park.
football|Football|6|5|ball()|outdoor
beach_ball|Beach Ball|5|5|beachball()|outdoor
kite|Kite|6|6|kite()|outdoor
spinning_top|Spinning Top|4|7|top()|outdoor
# ty_animals | Toy Animals | toy_shelf | 5 | 150 | Roar! Quack!
toy_dino|Toy Dinosaur|7|5|dino()|animal
rubber_duck|Rubber Duck|3|5|duck()|animal
# ty_music | Music Makers | toy_shelf | 6 | 400 | Start a tiny band.
drum|Toy Drum|8|6|drum()|music
xylophone|Xylophone|8|6|xylophone()|music
trumpet|Toy Trumpet|7|8|trumpet()|music
""", [("ty_play","bubbles pinwheel yoyo")]),
"bookstore": ("""
# bs_write | Pens & Pencils | grocery_shelf | 6 | 30 | Write, draw, repeat.
pencil|Pencil|1|6|pencil()|school
pen|Blue Pen|2|6|pen()|school
crayons|Crayons|4|6|crayons()|art
markers|Marker Pens|5|7|crayons(('rose','orange','teal','navy','green'),False)|art
eraser|Rubber|1|6|eraser()|school
sharpener|Sharpener|2|6|sharpener()|school
# bs_paper | Notebooks | bookcase | 6 | 200 | Fresh pages waiting.
notebook|Notebook|3|6|notebook('coral')|school
sketch_pad|Sketch Pad|4|7|notebook('sage')|art
craft_paper|Craft Paper|3|7|papers()|art
# bs_books | Books | bookcase | 6 | 300 | Open one and off you go.
story_book|Fairy Tale Book|7|6|book('purple','star')|book
animal_book|Animal Book|7|6|book('green','dog')|book
colouring_book|Colouring Book|4|6|book('pink','flower')|book,art
space_book|Space Book|8|8|book('navy','rocket')|book
ocean_book|Ocean Book|8|9|book('teal','fish')|book
# bs_art | Art Corner | grocery_shelf | 6 | 150 | Make something wonderful.
paint_set|Paint Set|6|6|paints()|art
paintbrush|Paintbrush|2|6|paintbrush()|art
glue_stick|Glue Stick|2|7|gluestick()|art,school
scissors|Safety Scissors|3|7|scissors()|art,school
# bs_school | School Things | grocery_shelf | 6 | 400 | Ready for the first bell.
school_bag|School Bag|12|6|schoolbag()|school
ruler|Ruler|1|6|ruler()|school
pencil_case|Pencil Case|5|7|pencilcase()|school
globe|Globe|14|9|globe()|school,learn
""", [("bs_art","stickers")]),
"flower_gift": ("""
# fg_flowers | Fresh Flowers | flower_stand | 7 | 60 | Picked with morning dew.
red_rose|Red Rose|3|7|rose('red')|flower
pink_rose|Pink Rose|3|7|rose('pink')|flower
sunflower|Sunflower|3|7|daisy('yellow','brown',14,18,1.25)|flower
red_tulip|Red Tulip|2|7|tulip('coral')|flower
yellow_tulip|Yellow Tulip|2|7|tulip('yellow')|flower
daisy|Daisy|2|8|daisy('white','yellow')|flower
lavender|Lavender|3|8|lavender()|flower
lily|White Lily|4|9|lily()|flower
# fg_plants | Bouquets & Plants | flower_stand | 7 | 500 | A little garden to go.
mixed_bouquet|Mixed Bouquet|10|7|bouquet()|flower,gift
cactus|Little Cactus|6|7|cactus()|plant
leafy_plant|Leafy Plant|7|8|potted()|plant
# fg_gifts | Gifts | gift_display | 7 | 250 | Someone will love this.
gift_box|Gift Box|5|7|gift('teal','yellow')|gift
gift_bag|Gift Bag|4|7|giftbag('lav','star')|gift
snow_globe|Snow Globe|9|8|snowglobe()|gift
flower_vase|Painted Vase|8|8|vase()|gift
# fg_cards | Cards & Ribbons | gift_display | 7 | 20 | The finishing touch.
heart_card|Heart Card|2|7|card('pink','heart')|card
sunny_card|Sunny Card|2|7|card('sky','sun')|card
red_ribbon|Red Ribbon|2|7|ribbon('red')|wrap
blue_ribbon|Blue Ribbon|2|8|ribbon('blue')|wrap
pink_balloon|Pink Balloon|2|8|balloon('pink')|party
""", [("fg_gifts","truffles choc_box")]),
"fashion": ("""
# fs_tops | Tops | clothing_rack | 8 | 200 | Soft, bright and comfy.
star_tee|Star T-shirt|6|8|tee('sky','star')|top
stripy_tee|Stripy T-shirt|6|8|tee('white',None,'coral')|top
blue_shirt|Smart Shirt|9|8|shirt('blue')|top
heart_jumper|Heart Jumper|11|9|jumper('sage','heart')|top,warm
# fs_bottoms | Bottoms | clothing_rack | 8 | 350 | Made for moving.
blue_jeans|Blue Jeans|11|8|trousers('navy',False,'sky')|bottom
green_trousers|Green Trousers|10|9|trousers('sage')|bottom
red_shorts|Red Shorts|7|8|trousers('coral',True)|bottom
pink_skirt|Pink Skirt|8|8|skirt('pink')|bottom
# fs_dresses | Dresses | clothing_rack | 8 | 300 | Twirl!
yellow_dress|Yellow Dress|13|8|dress('yellow','coral')|dress
flower_dress|Flower Dress|14|9|dress('mint','rose','flower')|dress
# fs_shoes | Shoes | grocery_shelf | 8 | 500 | Step this way.
red_trainers|Red Trainers|12|8|sneaker('red')|shoes
yellow_boots|Rain Boots|10|8|boots('yellow')|shoes,rain
sandals|Sandals|8|9|sandals()|shoes
cosy_socks|Cosy Socks|3|8|socks('purple')|shoes,warm
# fs_extras | Hats & Extras | gift_display | 8 | 150 | The perfect finish.
sun_hat|Sun Hat|7|8|sunhat()|hat
blue_cap|Blue Cap|6|8|cap('blue')|hat
bobble_hat|Bobble Hat|7|9|beanie()|hat,warm
handbag|Handbag|12|8|handbag('rose')|bag
sunglasses|Sunglasses|7|8|sunglasses()|accessory
wrist_watch|Wrist Watch|13|9|watch('teal')|accessory
scarf|Stripy Scarf|7|9|scarf()|accessory,warm
bead_necklace|Bead Necklace|6|10|necklace()|accessory
""", []),
"pet_store": ("""
# pt_food | Pet Food | grocery_shelf | 9 | 800 | Yum, say the pets.
dog_food|Dog Food|7|9|sack('orange','dog')|dog
cat_food|Cat Food|6|9|bag('lav','cat')|cat
fish_flakes|Fish Flakes|3|9|can('sky','fish','orange')|fish
bird_seed|Bird Seed|4|9|bag('sage','bird')|bird
dog_biscuits|Dog Biscuits|4|10|pack('red','bone')|dog
# pt_bowls | Bowls | homeware_shelf | 9 | 300 | Dinner is served.
dog_bowl|Dog Bowl|5|9|bowl('red','bone','brown')|dog
cat_bowl|Cat Bowl|5|9|bowl('sky','fish','wood')|cat
# pt_toys | Pet Toys | toy_shelf | 9 | 120 | Wag, pounce, play.
rope_toy|Rope Toy|4|9|rope()|dog
mouse_toy|Toy Mouse|3|9|mouse_toy()|cat
hamster_wheel|Hamster Wheel|8|10|wheel()|hamster
# pt_walk | Collars & Leads | gift_display | 9 | 100 | Walk time!
dog_collar|Dog Collar|6|9|collar('blue','tag')|dog
cat_collar|Bell Collar|5|9|collar('rose','bell')|cat
dog_lead|Dog Lead|7|9|leash()|dog
# pt_care | Grooming | grocery_shelf | 9 | 250 | Fluffy and fresh.
pet_brush|Pet Brush|5|9|petbrush()|dog,cat
pet_shampoo|Pet Shampoo|6|10|bottle('teal','paw','yellow')|dog
# pt_home | Beds & Homes | homeware_shelf | 9 | 1500 | A cosy place to nap.
pet_bed|Pet Bed|12|9|petbed()|dog,cat
pet_carrier|Pet Carrier|15|10|carrier()|cat
fish_bowl|Fish Bowl|12|9|fishtank()|fish
bird_house|Bird House|11|10|birdhouse()|bird
""", [("pt_care","sponge")]),
"home_kitchen": ("""
# hk_table | Cups & Plates | homeware_shelf | 10 | 300 | Set the table.
star_mug|Star Mug|5|10|mug('teal','star')|kitchen,fragile
heart_mug|Heart Mug|5|10|mug('butter','heart')|kitchen,fragile
plate|Flower Plate|6|10|plate()|kitchen,fragile
mixing_bowl|Mixing Bowl|7|10|mixbowl()|kitchen
cutlery|Cutlery Set|8|10|cutlery()|kitchen
# hk_cook | Cooking | homeware_shelf | 10 | 900 | Let's cook together.
cooking_pot|Cooking Pot|14|10|pot()|kitchen
frying_pan|Frying Pan|12|10|pan()|kitchen
kettle|Kettle|13|11|kettle()|kitchen
teapot|Teapot|11|11|teapot()|kitchen,fragile
rolling_pin|Rolling Pin|6|10|rollpin()|kitchen
whisk|Whisk|4|10|whisk()|kitchen
# hk_cosy | Cosy Home | homeware_shelf | 10 | 600 | Snuggle up.
towels|Soft Towels|8|10|towel()|home
cushion|Star Cushion|9|10|cushion()|home
blanket|Cosy Blanket|13|11|blanket()|home
rug|Round Rug|15|12|rug()|home
# hk_decor | Decorations | gift_display | 10 | 500 | Make it yours.
table_lamp|Table Lamp|14|10|lamp()|home,fragile
candle|Candle|5|10|candle()|home
wall_clock|Wall Clock|12|11|wallclock()|home,fragile
photo_frame|Photo Frame|7|10|frame()|home,fragile
# hk_tidy | Tidy Up | grocery_shelf | 10 | 700 | A place for everything.
storage_box|Storage Box|8|10|storage()|home
dustpan|Dustpan & Brush|6|10|dustpan()|clean
""", [("hk_tidy","broom bucket sponge"),("hk_decor","flower_vase")]),
"electronics": ("""
# el_sound | Music & Sound | homeware_shelf | 12 | 400 | Turn it up, just a bit.
headphones|Headphones|18|12|headphones()|sound
speaker|Speaker|20|12|speaker()|sound
radio|Radio|16|12|radio()|sound
microphone|Microphone|14|13|mic()|sound
# el_desk | Computers | homeware_shelf | 12 | 900 | Click, type, create.
keyboard|Keyboard|14|12|keyboard()|computer
computer_mouse|Computer Mouse|9|12|cmouse()|computer
laptop|Laptop|40|14|laptop()|computer,fragile
learning_tablet|Learning Tablet|28|13|tablet()|computer,fragile
# el_gadgets | Gadgets | gift_display | 12 | 250 | Clever little things.
camera|Camera|24|12|camera()|gadget,fragile
smart_phone|Phone|30|13|phone()|gadget,fragile
smart_watch|Smart Watch|22|12|watch('black','sky')|gadget
game_console|Game Pad|25|13|console()|gadget
telescope|Telescope|26|14|telescope()|gadget,learn
# el_home | Small Appliances | homeware_shelf | 12 | 1200 | Helpers for the home.
digital_clock|Digital Clock|10|12|digiclock()|appliance
toaster|Toaster|15|12|toaster()|appliance
blender|Blender|18|12|blender()|appliance
desk_fan|Desk Fan|14|13|fan()|appliance
robot_vacuum|Robot Vacuum|32|14|vacbot()|appliance
hair_dryer|Hair Dryer|13|13|dryer()|appliance
""", [("el_gadgets","batteries torch"),("el_home","light_bulb")]),
}
FOLDER = {"grocery":"grocery","mini_mart":"mini_mart","bakery":"bakery","toy_store":"toys","fashion":"fashion","bookstore":"stationery","flower_gift":"flowers_gifts","pet_store":"pet_supplies","home_kitchen":"home_kitchen","electronics":"electronics"}


def load():
    """returns (departments, products)"""
    depts, prods = [], []
    for store, (text, extra) in STORES.items():
        d = None
        for ln in text.strip().splitlines():
            if ln.startswith("#"):
                i, n, sh, lv, g, blurb = [x.strip() for x in ln[1:].split("|")]
                d = dict(id=i, name=n, store=store, shelfType=sh, unlockLevel=int(lv), grams=int(g), blurb=blurb, also=[])
                depts.append(d)
            else:
                i, n, pr, lv, art, tags = ln.split("|")
                prods.append(dict(id=i, name=n, store=store, dept=d["id"], price=int(pr), level=int(lv), art=art,
                                  tags=[t for t in tags.split(",") if t], shelfType=d["shelfType"], grams=d["grams"], blurb=d["blurb"]))
        for dep, ids in extra:
            next(x for x in depts if x["id"] == dep)["also"] = ids.split()
    ids = [p["id"] for p in prods]
    assert len(ids) == len(set(ids)), [i for i in ids if ids.count(i) > 1]
    for d in depts:
        assert all(a in ids for a in d["also"]), d
    return depts, prods


if __name__ == "__main__":
    d, p = load()
    from collections import Counter
    print(len(d), "departments", len(p), "products", Counter(x["store"] for x in p))
