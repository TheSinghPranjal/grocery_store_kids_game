"""Writes every JSON file under assets/data from curated tables."""
import json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from catalogue import load, FOLDER
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../assets/data")
depts, prods = load()
P = {p["id"]: p for p in prods}
STORE = [  # id, name, tagline, level, cost, special activities, map x, y (0-1)
 ("grocery", "Grocery Supermarket", "Where your story begins", 1, 0, ["weigh", "delivery", "arrange", "scan", "clean"], .125, .375),
 ("mini_mart", "Mini Mart", "Quick stops, big smiles", 3, 150, ["delivery", "arrange", "scan", "clean"], .31, .375),
 ("bakery", "Bakery & Sweet Shop", "Warm bread and pretty cakes", 4, 250, ["cake", "pack", "arrange", "delivery"], .5, .375),
 ("toy_store", "Toy Store", "Play, wrap and share", 5, 350, ["pack", "demo", "arrange", "delivery"], .69, .375),
 ("bookstore", "Books & Stationery", "Stories, pencils and paint", 6, 450, ["pack", "arrange", "delivery", "clean"], .875, .375),
 ("flower_gift", "Flower & Gift Shop", "Bouquets for every day", 7, 550, ["bouquet", "pack", "arrange", "delivery"], .125, .70),
 ("fashion", "Fashion & Accessories", "Dress up and shine", 8, 650, ["outfit", "fold", "delivery", "arrange", "pack"], .31, .70),
 ("pet_store", "Pet Supplies", "Treats for furry friends", 9, 750, ["pack", "arrange", "delivery", "clean"], .5, .70),
 ("home_kitchen", "Home & Kitchen", "Cosy things for every room", 10, 850, ["pack", "arrange", "delivery", "clean"], .69, .70),
 ("electronics", "Electronics & Gadgets", "Beep, click, wow!", 12, 1000, ["demo", "pack", "arrange", "delivery"], .875, .70),
]
# Colours a shop opens with; they become the player's to reuse anywhere.
LOOK = {"grocery": ("cream", "planks_wood", "classic"), "mini_mart": ("sky", "tiles_cream", "ocean"), "bakery": ("blush", "checks_rose", "berry"), "toy_store": ("sunny", "carpet_blue", "classic"),
    "bookstore": ("mint", "planks_wood", "leaf"), "flower_gift": ("lilac", "stone_path", "berry"), "fashion": ("blush", "carpet_plum", "royal"), "pet_store": ("mint", "checks_mint", "leaf"),
    "home_kitchen": ("peach", "tiles_cream", "ocean"), "electronics": ("sky", "carpet_blue", "royal")}
SL = {s[0]: s[3] for s in STORE}
PACK = {"bakery": "bakery_box", "electronics": "padded_box", "bookstore": "kit_bag", "pet_store": "kit_bag"}

# id | title | description | steps (";" between steps)
M = {}
M["shared"] = """
grocery|First Day at the Shop|Welcome! Help your very first customer find an apple and a banana.|serve:child_girl:apple,banana:tap
grocery|Little Shopkeeper School|Fill a shelf, then sweep up. A tidy shop is a happy shop.|restock:apple*2,carrot*2;clean:3
mini_mart|Two Shops, One Big Smile|Your second shop needs stock, and a neighbour is already waiting.|delivery:batteries*2,mint_gum*2;serve:adult_man:mint_gum,water:cash
bakery|District Birthday Party|Bake the cake and pack the treats for the street party.|cake:vanilla:pink:strawberry*3,candle*2:parent;pack:bakery:pink_cupcake*2,choc_cookie*2:bakery_box:purple:star:family_dad
electronics|Grand Opening of the District|Every shop is open! Show the gadgets and serve the first guests.|demo:radio,desk_fan,robot_vacuum;serve:elder_man:radio,batteries:card;serve:adult_woman:headphones,digital_clock:tap
"""
M["grocery"] = """
Arrange the Fruit Shelf|Put the fruit back where it belongs.|arrange:apple,milk,banana,bread
Help the First Customer|Someone would like breakfast things.|serve:adult_woman:milk,bread:tap
Scan Ten Products|Beep! Practise with the scanner.|scan:apple*3,orange*2,milk*2,bread*2,cheese:tap
Receive the First Delivery|The truck is here! Unpack and sort the boxes.|delivery:apple*2,milk*2,crisps*2
Find Five Shopping List Items|A longer list for a sharp-eyed shopkeeper.|serve:elder_woman:carrot,tomato,cheese,bread,water:card
Weigh Fresh Apples|Pop the fruit on the scale and print a label.|weigh:apple*3,banana*2
Refill the Dairy Section|The fridge looks empty. Fill it up!|restock:milk*3,yoghurt*3,eggs*2
Open Your First Checkout|Take coins and give the right change.|serve:adult_man:orange,lemon,popcorn:cash
Clean the Grocery Store|Oh no, a spill! Wipe every spot.|clean:6
Complete a Family Shopping Order|A big family needs a big shop.|serve:family_dad:milk*2,eggs,cereal,apple*3:card
Organise the Bakery Counter|Loaves here, bagels there.|arrange:bagel,baguette,butter,pasta,sliced_bread;restock:bread*3,bagel*2
Replenish the Freezer|Quick, before it melts!|delivery:ice_cream*2,ice_lolly*2,rice*2;restock:ice_cream*2,ice_lolly*3
Serve Three Customers|The shop is getting busy.|serve:child_boy:choc_bar,banana:tap;serve:elder_man:bread,honey:cash;serve:adult_woman:grapes,cheese,crackers:card
Expand the Grocery Aisles|New shelves need packets and jars.|delivery:flour*2,jam*2,soap*2;arrange:flour,jam,soap,frozen_peas
Pizza Night|Everything for a cheesy evening.|serve:parent:frozen_pizza,tomato*2,cheese,berry_fizz*2:cash
Weigh the Vegetable Patch|Potatoes, broccoli and corn, please.|weigh:potato*4,broccoli*2,corn*3
Baking Day|Help a baker fill the basket.|serve:baker:flour*2,sugar,eggs,butter:card;clean:4
Fruit Salad Party|So many colours!|serve:toy_kid:strawberry*2,grapes,pineapple,pear:tap
The Big Restock|Three departments at once.|restock:red_pepper*3,lettuce*3,shampoo*2;restock:frozen_fries*3,candy*3
Sparkling Clean Shop|Cleaning things for a cleaning day.|serve:adult_man:sponge*2,dish_soap,toilet_roll*2:cash;clean:7
Truck Full of Treats|Sort snacks, drinks and party things.|delivery:gummy_bears*2,iced_tea*2,ice_cubes*2,bubbles*2
Pumpkin Season|Heavy ones first!|weigh:pumpkin*2,mushroom*4;serve:elder_woman:pumpkin,mushroom*2,cream:card
Smoothie Saturday|Mango, blueberries and yoghurt.|serve:fashion:mango*2,blueberry*2,peach_yoghurt*2,coconut_water:tap
Neighbourhood Picnic|A picnic for the whole street.|serve:parent:sesame_bun*3,crisps*2,lemonade*2,cherry:cash;serve:family_dad:wraps*2,cucumber,stickers*2:card
Supermarket Star|Show everything you have learned!|delivery:kiwi*2,tea*2,bubble_bath*2;weigh:kiwi*4,garlic*3;serve:elder_man:tea,honey,rice_cakes,kiwi*2:cash
"""
M["mini_mart"] = """
Open the Mini Mart|A small shop with quick customers.|serve:child_boy:slushie:tap
Fill the Drink Cooler|Keep the cold drinks cold.|restock:slushie*3,water*3
Lunch in a Hurry|A sandwich and a drink to go.|serve:delivery:sandwich,water:tap
Beep, Beep, Bye!|Speedy scanning at the small till.|scan:sandwich*2,milk,mint_gum*2,soap:cash
Rainy Day Rush|Umbrellas are flying off the shelf.|serve:adult_woman:umbrella,hot_cocoa:card;serve:elder_man:umbrella,cup_noodles:cash
Tiny Shelf Tidy|Small shelves, neat rows.|arrange:batteries,slushie,sandwich,crisps,toothbrush
Lights Out!|The street needs torches and batteries.|delivery:torch*2,batteries*2,magazine*2;serve:parent:torch,batteries*2:tap
Snack Attack|Hungry children after school.|serve:toy_kid:crisps,ice_lolly*2:cash;serve:child_girl:hot_dog,fruit_tea:tap
Mop and Shop|Quick clean, quick sale.|clean:5;serve:pet_owner:rice_ball*2,orange_juice:card
Mini Mart Marathon|Three quick customers in a row.|serve:delivery:hot_dog,water:tap;serve:fashion:magazine,fruit_tea:card;serve:child_boy:plasters,choc_bar:cash
"""
M["bakery"] = """
Open the Bakery|Mmm, what is that smell?|serve:child_girl:choc_cookie,croissant:tap
Fresh from the Oven|Fill the counter with warm bread.|restock:country_loaf*3,braided_bread*2,croissant*3
Your First Cake|Follow the picture and decorate.|cake:vanilla:pink:strawberry*3:child_boy
Pack a Treat Box|Four treats, one pretty box.|pack:bakery:pink_donut*2,choc_cookie*2:bakery_box:red:heart:adult_woman
Tidy the Sweet Counter|Cookies with cookies, cakes with cakes.|arrange:choc_cookie,pink_cupcake,croissant,pink_donut,country_loaf
Breakfast for the Office|Pastries for a busy team.|serve:delivery:croissant*2,choc_pastry*2,fruit_danish:card
A Chocolate Dream|Cocoa cake with stars on top.|cake:cocoa:white:star*4:elder_woman;serve:elder_woman:choc_donut*2:cash
Muffin Morning|Muffins for the whole family.|delivery:muffin*2,cinnamon_swirl*2,choc_donut*2;serve:family_dad:muffin*3,cinnamon_swirl:tap
Gingerbread Friends|A box full of smiles.|pack:bakery:ginger_person*3,muffin:bakery_box:green:smile:parent
Birthday Surprise|Six candles, please!|cake:berry:lemon:candle*6:toy_kid;pack:bakery:pink_cupcake*3:bakery_box:blue:star:toy_kid
Macaron Magic|Little biscuits, big colours.|serve:fashion:macarons*2,eclair,truffles:card;restock:macarons*3,swirl_lolly*3
Master Baker|Cake, box and a line at the door!|cake:cocoa:mint:cherry*3,flower*2:baker;pack:bakery:cocoa_cake,macarons*2:bakery_box:purple:heart:baker;serve:elder_man:cherry_pie,braided_bread:cash
"""
M["toy_store"] = """
Open the Toy Shop|The bell rings, the toys are ready!|serve:toy_kid:teddy_bear:tap
Find a Birthday Present|Something with wheels, please.|serve:parent:toy_car,building_blocks:card
Toy Testing Table|Try each toy and see what it does.|demo:toy_train,rubber_duck,toy_car
Wrap a Birthday Gift|Box, paper, bow. Perfect!|pack:gift:bunny_plush:box_coral:yellow:star:child_girl
Sort the Toy Shelves|Cuddly, bouncy or clever?|arrange:teddy_bear,football,puzzle,toy_dino,toy_train
Wrap Three Customer Gifts|A very busy wrapping table.|pack:gift:toy_dino:box_blue:red:heart:child_boy;pack:gift:puzzle:box_yellow:purple:star:parent;pack:gift:football:box_teal:yellow:smile:family_dad
The Toy Truck|New toys have arrived.|delivery:kite*2,drum*2,rag_doll*2;restock:kite*3,rag_doll*2
Little Music Band|Drums, xylophones and lots of noise!|demo:drum,xylophone,toy_plane;serve:toy_kid:drum,xylophone:cash
Rocket Club|Three friends love space.|serve:child_boy:toy_rocket,spinning_top:tap;serve:child_girl:toy_rocket,abacus:cash
Toy Shop Hero|Presents for the whole class.|serve:adult_woman:board_game,robot,beach_ball:card;pack:gift:robot,toy_rocket:box_purple:green:star:adult_woman;demo:robot,trumpet
"""
M["bookstore"] = """
Open the Bookshop|Shh... stories are waiting.|serve:child_girl:story_book:tap
Back to School|Pencils, rubbers and rulers.|serve:child_boy:pencil*2,eraser,ruler:cash
Shelve the Books|Books, pens and bags each have a place.|arrange:story_book,pencil,notebook,school_bag,paint_set
Create a School Supply Kit|Everything for the first day.|pack:kit:notebook*2,pencil*2,eraser:kit_bag:blue:star:parent
Little Artist's Kit|Colours in a bag.|pack:kit:crayons,paint_set,paintbrush*2:kit_bag:yellow:heart:toy_kid
Paper Delivery|Careful, paper is heavy.|delivery:craft_paper*2,glue_stick*2,animal_book*2;restock:craft_paper*3,notebook*2
Story Time|Books for grandchildren.|serve:elder_woman:story_book,animal_book,colouring_book:card
Craft Afternoon|Snip, glue, sparkle.|pack:kit:craft_paper*2,safety,glue_stick,stickers:kit_bag:green:smile:child_girl;clean:5
Teacher's Big Order|A whole classroom of supplies.|serve:adult_man:pencil_case*2,markers*2,sketch_pad*2,ruler:card
World Explorer|Globes, oceans and outer space.|serve:family_dad:globe,ocean_book,space_book:cash;pack:kit:space_book,markers,notebook:kit_bag:red:star:child_boy
""".replace("safety", "scissors")
M["flower_gift"] = """
Open the Flower Shop|Good morning, tulips!|serve:elder_woman:red_tulip*2:tap
Water and Fill|Fresh flowers for the stand.|restock:red_rose*3,sunflower*3,yellow_tulip*3
Arrange a Fresh Bouquet|Three roses, wrapped with love.|bouquet:red_rose*3:pink:red:adult_man
Sunny Bouquet|Yellow, yellow, yellow!|bouquet:sunflower*2,yellow_tulip*2:sky:yellow:child_girl
Cards and Kisses|Find a card and a gift bag.|serve:child_boy:heart_card,gift_bag,pink_rose:cash
Prepare a Present|A chocolate surprise in a box.|pack:gift:choc_box,sunny_card:box_pink:red:heart:parent
Tidy the Gift Corner|Cards, plants and presents.|arrange:cactus,heart_card,gift_box,red_rose,blue_ribbon
Wedding Morning|White and lavender for a special day.|bouquet:lavender*2,daisy*3:mint:purple:fashion;serve:fashion:flower_vase,blue_ribbon:card
Balloons and Blooms|A get-well-soon delivery.|delivery:pink_balloon*2,leafy_plant*2,daisy*2;serve:pet_owner:pink_balloon*2,leafy_plant:tap
Flower Festival|The whole street smells wonderful.|bouquet:lily*2,pink_rose*2,lavender:butter:green:elder_woman;pack:gift:snow_globe,sunny_card:box_blue:yellow:star:elder_man;serve:adult_woman:mixed_bouquet,cactus:cash
"""
M["fashion"] = """
Open the Fashion Shop|Mirror, mirror, ready!|serve:fashion:star_tee:tap
Organise the Clothing Rack|Tops here, shoes there.|arrange:star_tee,blue_jeans,yellow_dress,red_trainers,sun_hat
Match the Requested Outfit|Pick the clothes in the picture.|outfit:child_boy:star_tee,red_shorts,blue_cap:S
Fold It Neatly|Fold, fold, pat.|fold:star_tee,blue_jeans,stripy_tee
Rainy Day Look|Splashing in style.|outfit:toy_kid:stripy_tee,blue_jeans,yellow_boots:S;serve:toy_kid:yellow_boots,cosy_socks:cash
Summer Holiday|Hats, shorts and sunglasses.|serve:adult_man:red_shorts*2,sunglasses,sun_hat:card
Party Time|Something that twirls.|outfit:adult_woman:yellow_dress,red_trainers,sun_hat:M;pack:gift:handbag:box_pink:purple:heart:adult_woman
Warm and Woolly|Winter is coming.|delivery:heart_jumper*2,scarf*2,bobble_hat*2;fold:heart_jumper,green_trousers
Window Display|Dress the mannequin for the window.|outfit:mannequin:flower_dress,sandals,sun_hat:M;serve:fashion:flower_dress,sandals:tap
Style Superstar|Everyone wants your advice!|outfit:elder_man:blue_shirt,green_trousers,bobble_hat:L;outfit:parent:heart_jumper,pink_skirt,sandals:M;serve:elder_man:wrist_watch,scarf:card
"""
M["pet_store"] = """
Open the Pet Shop|Woof! The first customer has four legs.|serve:pet_owner:dog_food,dog_bowl:tap
Fill the Food Shelf|Hungry pets are coming.|restock:dog_food*3,cat_food*3,fish_flakes*3
Prepare a Pet Care Kit|A new puppy needs a few things.|pack:kit:dog_collar,dog_lead,rope_toy:kit_bag:blue:heart:pet_owner
Whose Is It?|Food, toys and beds go in their places.|arrange:cat_food,mouse_toy,pet_bed,dog_collar,pet_brush
Kitten Comes Home|Soft, cosy and full of play.|serve:child_girl:cat_bowl,mouse_toy,cat_collar:cash
Fish Friends|One bowl and a tin of flakes.|serve:child_boy:fish_bowl,fish_flakes*2:card;clean:5
Pet Parade Delivery|Boxes for every kind of pet.|delivery:bird_seed*2,dog_lead*2,pet_bed*2,rope_toy*2
Bath Day Kit|Bubbles and brushes.|pack:kit:pet_shampoo,pet_brush,sponge*2:kit_bag:yellow:smile:elder_man
Bird Garden|Welcome the birds to the garden.|serve:elder_woman:bird_house,bird_seed*2:tap;restock:bird_seed*3,bird_house*2
Best Friends Forever|Help three pet families.|serve:pet_owner:dog_biscuits*2,rope_toy,pet_bed:card;pack:kit:cat_food,cat_bowl,mouse_toy:kit_bag:purple:heart:parent;serve:toy_kid:hamster_wheel:cash
"""
M["home_kitchen"] = """
Open the Home Shop|Cups and cushions are ready.|serve:elder_man:star_mug:tap
Set the Shelf|Plates and mugs in neat rows.|restock:star_mug*3,plate*3,heart_mug*2
Build a Kitchen Set|A first kitchen for a new home.|pack:kit:cooking_pot,cutlery,plate*2:box_teal:yellow:star:adult_woman
A Place for Everything|Cook, cosy or tidy?|arrange:frying_pan,cushion,storage_box,plate,table_lamp
Handle with Care|Wrap up the fragile things.|pack:fragile:star_mug,heart_mug,photo_frame:padded_box:red:heart:fashion
Pancake Morning|Bowl, whisk, pan, flip!|serve:baker:mixing_bowl,whisk,frying_pan:cash
Cosy Corner|Something soft for reading time.|serve:parent:cushion*2,candle,table_lamp:card;clean:6
Tea for Two|A teapot and two mugs.|pack:fragile:teapot,heart_mug*2:padded_box:green:smile:elder_woman;serve:elder_woman:kettle:tap
Moving Day|A truck full of home things.|delivery:storage_box*2,blanket*2,wall_clock*2,rolling_pin*2;restock:blanket*2,storage_box*3
Home Sweet Home|Make a whole house feel happy.|serve:family_dad:rug,table_lamp,wall_clock:card;pack:kit:cooking_pot,rolling_pin,towels:box_coral:blue:heart:adult_man;arrange:kettle,rug,plate,dustpan,candle
"""
M["electronics"] = """
Open the Gadget Shop|Beep boop! Welcome in.|serve:adult_man:headphones:tap
Press the Button|Switch on each gadget on the table.|demo:radio,digital_clock,toaster
Pack an Electronics Order|Soft padding keeps gadgets safe.|pack:fragile:camera,batteries*2:padded_box:blue:star:adult_woman
Plug and Place|Sound, screens and small helpers.|arrange:speaker,keyboard,camera,blender
Desk Upgrade|For a very busy desk.|serve:fashion:keyboard,computer_mouse,smart_watch:card
Gadget Delivery|Open gently, please.|delivery:desk_fan*2,learning_tablet*2,microphone*2;restock:microphone*2,desk_fan*2
Karaoke Night|One, two, three, sing!|demo:microphone,speaker,game_console;serve:parent:microphone,speaker:cash
Stargazers|Look up! Pack the telescope.|serve:elder_man:telescope,torch:card;pack:fragile:telescope,camera:padded_box:purple:heart:family_dad;demo:laptop,robot_vacuum
"""


def items(s):
    out = []
    for x in s.split(","):
        a, _, n = x.partition("*"); assert a in P, a; out.append({"product": a, "qty": int(n or 1)})
    return out
def pairs(s): return [{"id": x.partition("*")[0], "qty": int(x.partition("*")[2] or 1)} for x in s.split(",")]


def step(t, store):
    k, *a = t.split(":"); d = {"type": k, "store": store}
    if k == "serve": d.update(customer=a[0], items=items(a[1]), payment=a[2])
    elif k == "scan": d.update(items=items(a[0]), payment=a[1], customer="adult_man")
    elif k in ("restock", "delivery", "arrange", "weigh", "fold", "demo"): d.update(items=items(a[0]))
    elif k == "clean": d.update(count=int(a[0]))
    elif k == "pack": d.update(theme=a[0], items=items(a[1]), container=a[2], bow=a[3], label=a[4], customer=a[5])
    elif k == "bouquet": d.update(type="pack", theme="bouquet", items=items(a[0]), container="wrap_" + a[1], bow=a[2], label="heart", customer=a[3])
    elif k == "cake": d.update(base=a[0], icing=a[1], toppings=pairs(a[2]), customer=a[3])
    elif k == "outfit": d.update(customer=a[0], items=items(a[1]), size=a[2])
    else: raise ValueError(k)
    return d


def missions():
    res = []
    for group, text in M.items():
        prev = 0
        for i, ln in enumerate(text.strip().splitlines(), 1):
            q = ln.split("|"); store = q.pop(0) if group == "shared" else group
            title, desc, st = q; steps = [step(s, store) for s in st.split(";")]
            lv = max([prev if group != "shared" else 0, SL[store]] + [P[x["product"]]["level"] for s in steps for x in s.get("items", [])])
            if group == "electronics" or (group == "shared" and i == 5): lv = max(lv, 12)
            prev = lv; n = sum(x["qty"] for s in steps for x in s.get("items", [])) + sum(s.get("count", 0) // 2 for s in steps)
            res.append({"id": f"{group}_{i:02d}", "title": title, "description": desc, "store": store, "group": group, "order": i, "requiredLevel": lv,
                        "difficulty": 1 if n <= 5 else 2 if n <= 10 else 3, "steps": steps,
                        "tutorial": steps[0]["type"] if (group == "shared" or (group == "grocery" and i <= 8)) else None,
                        "optional": {"kind": "no_hints", "text": "Finish without using a hint", "coins": 10},
                        "stars": {"three": len(steps), "two": len(steps) * 3}, "reward": {"coins": 25 + 10 * len(steps) + 2 * lv, "xp": 50}})
    return res


CUST = [("child_girl", "Zuri", "school", "cheerful", "bookstore", 1.0), ("child_boy", "Finn", "quick", "curious", "mini_mart", 1.0), ("adult_man", "Marcus", "bulk", "calm", "grocery", 1.1), ("adult_woman", "Elena", "gift", "kind", "flower_gift", 1.1),
 ("parent", "Priya", "family", "busy", "grocery", 1.2), ("family_dad", "Tom", "family", "funny", "grocery", 1.2), ("elder_woman", "Nana Rose", "regular", "gentle", "bakery", 1.1), ("elder_man", "Mr Otis", "regular", "patient", "home_kitchen", 1.1),
 ("delivery", "Ravi", "quick", "speedy", "mini_mart", 1.0), ("baker", "Greta", "bulk", "jolly", "bakery", 1.1), ("fashion", "Amara", "special", "stylish", "fashion", 1.2), ("toy_kid", "Yuki", "birthday", "excited", "toy_store", 1.1), ("pet_owner", "Rowan", "special", "warm", "pet_store", 1.1)]
UP = [("shelves", "Bigger Shelves", "Each product gets 2 more spaces on the shelf.", "shelf", 80, 3), ("storage", "Roomy Stock Room", "Keep 10 more of each product in the warehouse.", "inventory", 70, 3),
      ("checkout", "Faster Till", "Customers pay 10% extra as a thank-you.", "scan", 120, 3), ("trolley", "Larger Trolley", "Carry 6 more items in the trolley.", "cart", 60, 3), ("size", "Expand the Shop", "Add space for one more decoration and one more visitor.", "expand", 150, 3)]
STAFF = [("greeter", "Greeter", "Says hello and gives one free hint in every task.", "assistant", 200), ("stocker", "Shelf Helper", "Refills shelves from the stock room after every task.", "shopkeeper_leo", 260), ("bagger", "Bag Helper", "Packs the shopping bags at the till.", "assistant", 220)]
WALL = [("cream", "Vanilla", "#FFF1D0", 0), ("mint", "Mint", "#D5F0E0", 40), ("sky", "Sky", "#D3EBF8", 40), ("blush", "Blush", "#FFDDE2", 40), ("lilac", "Lilac", "#E6DBF5", 60), ("sunny", "Sunshine", "#FFE9A0", 60), ("peach", "Peach", "#FFD9BD", 60)]
FLOOR = [("planks_wood", "Wooden Planks", "planks", "#F3B873", 0), ("tiles_cream", "Cream Tiles", "tiles", "#FBE8C8", 50), ("checks_mint", "Mint Checks", "checks", "#AEEBCB", 60), ("checks_rose", "Rose Checks", "checks", "#FFB9C6", 60), ("stone_path", "Garden Stones", "stone", "#DCD3C4", 70), ("carpet_blue", "Blue Carpet", "carpet", "#9AD0F5", 80), ("carpet_plum", "Plum Carpet", "carpet", "#CBAEF2", 80)]
DECOR = [("plant_leafy", "Leafy Plant", "plant", 30), ("plant_cactus", "Happy Cactus", "plant", 30), ("plant_flowers", "Flower Bucket", "plant", 45), ("plant_tree", "Orange Tree", "plant", 80), ("banner_rainbow", "Rainbow Flags", "banner", 40), ("banner_sweet", "Candy Flags", "banner", 40), ("banner_lights", "Garden Lights", "banner", 70), ("banner_stars", "Star Garland", "banner", 70),
 ("display_bench", "Rainbow Bench", "display", 60), ("display_balloons", "Balloons", "display", 35), ("display_bear", "Big Bear", "display", 90), ("display_lamp", "Reading Lamp", "display", 50), ("display_clock", "Wall Clock", "display", 50), ("display_rug", "Round Rug", "display", 65)]
EVDEC = [("event_snowman", "Snow Friend", "Winter Wonder", [12, 1, 2]), ("event_blossom", "Blossom Tree", "Spring Bloom", [3, 4, 5]), ("event_beach", "Beach Corner", "Summer Splash", [6, 7, 8]), ("event_pumpkin", "Smiling Pumpkin", "Autumn Harvest", [9, 10, 11])]
SIGN = [("classic", "Classic", "#E8352F", 0), ("leaf", "Leafy", "#43AD38", 30), ("ocean", "Ocean", "#2F92DE", 30), ("berry", "Berry", "#EE4F87", 30), ("royal", "Royal", "#8A55CC", 50)]
ACH = [("first_sale", "First Sale", "Serve 1 customer", "customers", 1, 20, "bronze"), ("friendly_face", "Friendly Face", "Serve 10 customers", "customers", 10, 50, "silver"), ("town_favourite", "Town Favourite", "Serve 50 customers", "customers", 50, 150, "gold"),
 ("beep", "Beep Beep", "Scan 25 items", "scanned", 25, 30, "bronze"), ("scan_star", "Scanner Star", "Scan 200 items", "scanned", 200, 120, "gold"), ("stacker", "Shelf Stacker", "Place 30 items on shelves", "restocked", 30, 40, "bronze"), ("stock_hero", "Stock Hero", "Place 150 items on shelves", "restocked", 150, 120, "gold"),
 ("unboxer", "Box Opener", "Sort 20 delivery items", "sorted", 20, 40, "bronze"), ("sorter", "Super Sorter", "Sort 100 items", "sorted", 100, 100, "silver"), ("weigher", "On the Scale", "Weigh 10 things", "weighed", 10, 50, "silver"), ("cleaner", "Squeaky Clean", "Wipe 30 spots", "cleaned", 30, 50, "silver"),
 ("wrapper", "Wrap Star", "Pack 10 boxes or bouquets", "packed", 10, 60, "silver"), ("cake_artist", "Cake Artist", "Decorate 5 cakes", "cakes", 5, 60, "silver"), ("stylist", "Stylist", "Create 5 outfits", "outfits", 5, 60, "silver"), ("folder", "Perfect Fold", "Fold 10 clothes", "folded", 10, 40, "bronze"), ("tester", "Gadget Tester", "Test 10 toys or gadgets", "tested", 10, 40, "bronze"),
 ("missions_10", "On a Roll", "Finish 10 missions", "missions", 10, 60, "bronze"), ("missions_50", "Big Dreamer", "Finish 50 missions", "missions", 50, 200, "silver"), ("missions_120", "Retail Legend", "Finish all 120 missions", "missions", 120, 500, "gold"), ("perfect_10", "Triple Star", "Get 3 stars on 10 missions", "perfect", 10, 80, "silver"),
 ("two_shops", "Two Shops", "Own 2 shops", "stores", 2, 50, "bronze"), ("five_shops", "Shop Street", "Own 5 shops", "stores", 5, 150, "silver"), ("ten_shops", "Whole District", "Own all 10 shops", "stores", 10, 400, "gold"), ("decorator", "Decorator", "Buy 5 decorations", "decor", 5, 60, "bronze")]
DAILY = [("serve", "Serve 3 customers", "customers", 3, 30), ("scan", "Scan 12 items", "scanned", 12, 25), ("stock", "Fill 10 shelf spaces", "restocked", 10, 25), ("clean", "Wipe 5 spots", "cleaned", 5, 20), ("sort", "Sort 8 items", "sorted", 8, 25), ("mission", "Finish 1 mission", "missions", 1, 30)]


def dump(p, o):
    f = f"{OUT}/{p}"; os.makedirs(os.path.dirname(f), exist_ok=True); json.dump(o, open(f, "w"), ensure_ascii=False, indent=1)


if __name__ == "__main__":
    ms = missions(); assert len(ms) == 120, len(ms)
    img = lambda p: f"assets/art/products/{FOLDER[p['store']]}/product_{FOLDER[p['store']]}_{p['id']}.webp"
    for s in STORE:
        dump(f"products/{s[0]}.json", [{"id": p["id"], "name": p["name"], "categoryId": p["dept"], "storeType": p["store"], "imageAsset": img(p), "iconAsset": img(p), "basePrice": p["price"], "unlockedAtLevel": p["level"],
            "stockCapacity": 10 if p["grams"] <= 500 else 8, "weight": p["grams"], "barcode": f"{20_0000_0000 + prods.index(p) * 7919:010d}", "shelfType": p["shelfType"], "isPerishable": p["dept"] in ("produce", "dairy", "bread", "bk_bread", "bk_pastry", "bk_cakes", "fg_flowers", "mm_food"),
            "isStackable": p["shelfType"] in ("grocery_shelf", "homeware_shelf", "bookcase"), "productDescription": p["blurb"], "rarity": "rare" if p["price"] >= 20 else "special" if p["price"] >= 10 else "common", "tags": p["tags"]} for p in prods if p["store"] == s[0]])
    dump("stores/stores.json", [{"id": s[0], "name": s[1], "tagline": s[2], "unlockLevel": s[3], "unlockCost": s[4], "activities": ["serve", "restock"] + s[5], "mapX": s[6], "mapY": s[7], "container": PACK.get(s[0], "box_coral"), "look": dict(zip(("wall", "floor", "sign"), LOOK[s[0]])),
        "building": f"assets/art/illustrations/illustration_building_{s[0]}.webp", "details": f"assets/art/backgrounds/{s[0]}/background_store_{s[0]}_details.webp",
        "departments": [{"id": d["id"], "name": d["name"], "shelfType": d["shelfType"], "unlockLevel": d["unlockLevel"], "products": [p["id"] for p in prods if p["dept"] == d["id"]] + d["also"]} for d in depts if d["store"] == s[0]]} for s in STORE])
    for g in M: dump(f"missions/{g}.json", [m for m in ms if m["group"] == g])
    dump("customers/customers.json", [dict(zip(("id", "name", "type", "personality", "preferredStore", "rewardMultiplier"), c)) for c in CUST])
    k = lambda ks, t: [dict(zip(ks, x)) for x in t]
    dump("progression/economy.json", {"startCoins": 60, "level": {"base": 90, "growth": 12, "max": 20}, "replayCoinPercent": 40, "deliveryPercent": 50, "freePlayBonus": 5, "checkoutBonusPercent": 10,
        "upgrades": k(("id", "name", "description", "icon", "baseCost", "maxLevel"), UP), "staff": k(("id", "name", "description", "character", "cost"), STAFF)})
    dump("progression/decor.json", {"walls": k(("id", "name", "color", "cost"), WALL), "floors": k(("id", "name", "pattern", "color", "cost"), FLOOR), "signs": k(("id", "name", "color", "cost"), SIGN),
        "items": k(("id", "name", "kind", "cost"), DECOR) + [{"id": a, "name": b, "kind": "display", "cost": 0, "event": c} for a, b, c, _ in EVDEC]})
    dump("progression/achievements.json", k(("id", "name", "description", "counter", "target", "coins", "badge"), ACH))
    dump("progression/daily.json", {"goals": k(("id", "text", "counter", "target", "coins"), DAILY), "events": [{"name": c, "reward": a, "months": m, "counter": "customers", "target": 8} for a, _, c, m in EVDEC]})
    from collections import Counter
    print(len(prods), "products;", len(ms), "missions; per level", sorted(Counter(m["requiredLevel"] for m in ms).items()), "types", Counter(s["type"] for m in ms for s in m["steps"]))
