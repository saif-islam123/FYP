// class CropAdviceData {
//   /// Key = Crop Name
//   /// Value = Lifecycle advice steps

//   static const Map<String, List<String>> advice = {
//     /// 🌾 WHEAT
//     /// 🌾 WHEAT
//     "Wheat": [
//       "Prepare land with deep ploughing 5–6 times to ensure a well-leveled seedbed.",
//       "Use certified seeds and sow at 1.5 cm planting depth.",
//       "Sow during optimal timing: Nov 1–30 (early November is best). Increase seed rate to 60 kg/acre for late sowing.",
//       "Apply phosphorus and potash (DAP/SOP/MOP) at sowing; nitrogen in split doses focusing on Crown Root Initiation (CRI), tillering, and grain filling stages.",
//       "Apply micronutrients: 6 kg zinc sulfate (33%) and 2.5 kg boric acid (17%) per acre.",
//       "Maintain consistent soil moisture, especially during CRI, tillering, booting, and grain filling.",
//       "Control weeds proactively: use herbicides like Sulfosulfuron (0.025 kg/ha) or Clodinofop+Metsulfuron.",
//       "Monitor pests and diseases regularly and manage as needed.",
//       "Avoid excessive irrigation to prevent lodging; stop irrigation before harvest.",
//       "Harvest when grains turn golden and moisture content is appropriate; store in dry, aerated bins to prevent mold.",
//     ],

//     /// 🌾 RICE
//     /// 🌾 RICE
//     "Rice": [
//       "Select high-vigor varieties (e.g., IRRI-6, Basmati 700, KSK-133) and treat seeds to remove damaged ones.",
//       "Level the field precisely and puddle thoroughly to create a stable, wet seedbed.",
//       "Raise nursery seedlings or use direct wet seeding (60 kg/ha seed rate).",
//       "Transplant seedlings in lines (30x15 cm) for better weed control or broadcast for wet seeding.",
//       "Maintain 1.5–3 inches of standing water to suppress weeds and manage heat stress.",
//       "Apply fertilizers: Nitrogen in split doses, check Zinc deficiency, and add P & K as required.",
//       "Control weeds early using appropriate herbicides before fertilizer application.",
//       "Monitor pests regularly and apply pesticides as needed.",
//       "Drain water before harvest to allow field drying.",
//       "Harvest when grains mature and store properly in dry, aerated conditions.",
//     ],

//     /// 🌽 MAIZE
//     "Maize": [
//       "Select high-yield hybrid seeds (e.g., DK777, 9089) suited for your region.",
//       "Prepare a deep, well-drained, fine seedbed (pH 5.8–7.0).",
//       "Plant seeds in early rains (or Jan-Feb for spring) with 90 cm row and 30 cm plant spacing.",
//       "Apply basal NPK fertilizer at sowing and top-dress nitrogen after 3.5–6 weeks.",
//       "Irrigate for germination and during tasseling.",
//       "Control weeds in the first six weeks using manual or chemical methods.",
//       "Monitor pests regularly and apply IPM strategies.",
//       "Avoid overwatering; stop irrigation before harvest.",
//       "Harvest mature cobs when kernels reach physiological maturity.",
//     ],

//     /// 🧵 COTTON
//     "Cotton": [
//       "Use high-quality delinted Bt cotton seeds; sow early (April to mid-May).",
//       "Prepare fertile, well-drained soil and maintain proper plant spacing (approx. 2.5 ft).",
//       "Treat seeds with recommended pesticides to prevent early-stage diseases.",
//       "Apply balanced fertilizer including NPK and Sulphur at sowing and later stages.",
//       "Irrigate regularly, especially during flowering and boll formation.",
//       "Control weeds manually, mechanically, or chemically.",
//       "Monitor for bollworms and other pests; apply IPM strategies.",
//       "Perform detopping 90–100 days after sowing to increase boll production.",
//       "Stop irrigation before picking.",
//       "Harvest opened bolls and store safely.",
//     ],

//     /// 🍬 SUGARCANE
//     "Sugarcane": [
//       "Plant high-yield varieties (e.g., CPF-237, CoJ-84) during Oct–Nov or Feb–Mar.",
//       "Prepare deep-ploughed soil and plant healthy cane setts with proper spacing (90–120 cm).",
//       "Apply full phosphorus and potash at planting; nitrogen in split doses.",
//       "Use micronutrients like Zinc/Iron as needed (approx. 3.19 kg/acre).",
//       "Irrigate consistently, especially during early growth and tillering.",
//       "Control weeds 20–25 days after planting and manage pests (shoot borer, termites).",
//       "Monitor crop regularly and adjust irrigation for maximum growth.",
//       "Intercrop with vegetables like potato or onion for extra income.",
//       "Stop irrigation before harvest.",
//       "Harvest mature canes and limit ratoon cycles to two for best profitability.",
//     ],

//     /// 🥔 POTATO
//     "Potato": [
//       "Cut large seed tubers 5–7 days before planting to allow 'scab' formation.",
//       "Plant with eyes facing upwards, 14–21 days before last frost.",
//       "Prepare loose, sandy-loam soil with high nutrient levels (esp. potassium).",
//       "Apply balanced fertilizers and irrigate regularly for consistent soil moisture.",
//       "Earth up soil around stems as plants grow to protect tubers.",
//       "Control blight and other diseases with recommended fungicides.",
//       "Apply nutrients based on growth stage to maximize yield.",
//       "Reduce irrigation at maturity to allow proper tuber skin formation.",
//       "Harvest early potatoes after flowering; storage potatoes when vines die.",
//       "Store tubers properly in dry, ventilated conditions.",
//     ],

//     /// 🍅 TOMATO
//     "Tomato": [
//       "Raise healthy nursery seedlings and transplant deep (up to first leaves).",
//       "Prepare fertile, well-draining soil with compost and proper pH.",
//       "Space plants 18–36 inches apart for air circulation and sunlight.",
//       "Provide staking, cages, or trellises to support plant growth.",
//       "Irrigate deeply 2–3 times per week, maintaining even soil moisture.",
//       "Apply balanced fertilizer early (low N), then high K at flowering/fruiting stage.",
//       "Control pests and diseases proactively; avoid wetting foliage to prevent fungal infection.",
//       "Prune 'suckers' and unnecessary branches to improve yield.",
//       "Harvest fruits when fully colored and firm but slightly tender to pressure.",
//       "Continue harvesting ripe fruits regularly and manage plant health.",
//     ],

//     /// 🧅 ONION
//     /// 🧅 ONION
//     "Onion": [
//       "Prepare fine, well-drained sandy loam soil (pH 6–7) with deep ploughing and added compost or well-decomposed dung.",
//       "Sow seeds or sets 3–4 inches apart in early spring or autumn; for large bulbs, use 6-inch spacing.",
//       "Set transplants/sets at a depth of 1–2 cm.",
//       "Side-dress with nitrogen in May/June; use fertilizers high in phosphorus for early root growth.",
//       "Irrigate consistently while roots form and bulbs develop; reduce watering once bulbs mature.",
//       "Keep field weed-free to promote bulb growth.",
//       "Monitor pests (thrips, rot) and prevent diseases.",
//       "Harvest when green tops turn brown, dry, and fall over.",
//       "Cure harvested bulbs in dry, ventilated areas for 1–2 weeks.",
//       "Store onions in a cool, dry, and well-ventilated place.",
//     ],

//     /// 🌶️ CHILI
//     "Chili": [
//       "Raise strong nursery seedlings (4–6 weeks old) using a mix of cocopeat, compost, and soil.",
//       "Transplant seedlings to raised beds or ridges to improve drainage and prevent root rot.",
//       "Select varieties suited to your region (green or red hybrids).",
//       "Maintain spacing: Green Chili (60–75 cm between rows, 30–45 cm between plants); Red/Hybrid (75–90 cm rows, 45–50 cm plants).",
//       "Keep soil consistently moist; drip irrigation is recommended every 5–7 days.",
//       "Apply balanced fertilizers (NPK = 120 N - 60 P₂O₅ - 100 K₂O per acre) and FYM at land prep (4–6 tons/acre).",
//       "Control weeds regularly and monitor pests (Leaf Curl Virus, Anthracnose, Bacterial Wilts, Root Rot).",
//       "Apply nutrients at proper growth stages to maximize fruit size and yield.",
//       "Harvest mature chilies 1–2 times per week as they ripen.",
//       "Store harvested chilies in a ventilated, dry place.",
//     ],

//     /// 🧄 GARLIC
//     "Garlic": [
//       "Plant disease-free cloves in autumn (Sept–Nov) in full sun with well-drained, fertile soil.",
//       "Space cloves 15 cm apart and 5–10 cm deep with pointed end up.",
//       "Prepare soil with compost or well-decomposed manure for nutrition.",
//       "Irrigate consistently but avoid waterlogging; reduce irrigation 2–3 weeks before harvest.",
//       "Control weeds and monitor pests regularly.",
//       "Mulch during winter to retain moisture and protect bulbs.",
//       "Harvest when bottom 2–3 leaves turn yellow/brown.",
//       "Cure bulbs by hanging or drying in a cool, shaded area for 2–3 weeks.",
//       "Differentiate planting based on type: Hardneck for cold climates, Softneck for warmer climates.",
//       "Store garlic in dry, ventilated areas to prevent rot.",
//     ],

//     /// 🌼 MUSTARD
//     "Mustard": [
//       "Prepare well-drained loamy soil (pH 6.0–7.5) with proper tillage.",
//       "Sow seeds between Sept 30 and late October in rows (row-to-row 45 cm, plant-to-plant 10–15 cm, depth 1.5–2 cm).",
//       "Use 2.5–3 kg seeds per acre for line sowing.",
//       "Apply fertilizers: 75 kg SSP, 35 kg Urea, 13 kg MOP, 10 kg Zinc Sulphate per acre at sowing; focus on higher sulfur for oil quality.",
//       "Irrigate at flower initiation (35–40 days) and again at pod formation.",
//       "Control weeds effectively and monitor aphids; use organic (neem oil) or chemical (Imidacloprid) control if needed.",
//       "Reduce irrigation toward maturity.",
//       "Harvest when 75% of pods turn yellow-brown, preferably early in the morning to reduce shattering.",
//       "Dry harvested seeds properly to prevent moisture damage.",
//       "Follow frost protection practices if needed (e.g., spraying Thiourea).",
//     ],

//     /// 🌻 SUNFLOWER
//     "Sunflower": [
//       "Plant in full sun (6–8 hours/day) with well-draining soil (pH 6.5–8.0).",
//       "Deep plough soil to allow roots to grow 3 feet deep.",
//       "Direct sow seeds 1–2 inches deep, spaced 12–18 inches apart (6–12 inches for smaller varieties).",
//       "Apply moderate nitrogen early; use potassium/phosphate once buds form.",
//       "Water consistently, especially during budding and flowering stages.",
//       "Control weeds within the first four weeks and monitor for pests/birds.",
//       "Apply nutrients at proper growth stages to maximize seed yield.",
//       "Reduce irrigation near harvest to allow seed maturation.",
//       "Harvest when back of flower head turns yellow/brown and bracts dry.",
//       "Use row-crop harvesting machinery for larger fields to minimize seed loss.",
//     ],

//     /// 🥭 MANGO
//     "Mango": [
//       "Plant grafted saplings.",
//       "Prepare pits.",
//       "Irrigate regularly.",
//       "Apply manure yearly.",
//       "Prune branches.",
//       "Control pests.",
//       "Manage flowering.",
//       "Care fruit development.",
//       "Harvest mature fruits.",
//       "Store properly.",
//     ],

//     /// 🍌 BANANA
//     "Banana": [
//       "Prepare pits.",
//       "Plant suckers.",
//       "Irrigate regularly.",
//       "Apply fertilizers.",
//       "Remove extra suckers.",
//       "Support plants.",
//       "Control pests.",
//       "Maintain moisture.",
//       "Harvest bunches.",
//       "Cut plant after harvest.",
//     ],

//     /// 🥒 CUCUMBER
//     "Cucumber": [
//       "Prepare fertile soil.",
//       "Sow seeds.",
//       "Apply compost.",
//       "Irrigate regularly.",
//       "Provide support.",
//       "Control weeds.",
//       "Monitor pests.",
//       "Apply nutrients.",
//       "Harvest tender fruits.",
//       "Continue harvesting.",
//     ],

//     /// 🥬 CABBAGE
//     "Cabbage": [
//       "Prepare fertile soil.",
//       "Raise seedlings.",
//       "Transplant plants.",
//       "Irrigate regularly.",
//       "Apply fertilizers.",
//       "Control weeds.",
//       "Monitor pests.",
//       "Maintain moisture.",
//       "Harvest mature heads.",
//       "Store in cool place.",
//     ],

//     /// 🥦 CAULIFLOWER
//     "Cauliflower": [
//       "Prepare soil.",
//       "Raise nursery plants.",
//       "Transplant seedlings.",
//       "Irrigate regularly.",
//       "Apply fertilizers.",
//       "Control weeds.",
//       "Protect curds.",
//       "Monitor pests.",
//       "Harvest mature heads.",
//       "Store properly.",
//     ],

//     /// 🫚 ADRAK (GINGER)
//     "Adrak": [
//       "Prepare loose soil.",
//       "Plant rhizomes.",
//       "Apply compost.",
//       "Irrigate regularly.",
//       "Mulch soil.",
//       "Control weeds.",
//       "Monitor pests.",
//       "Apply fertilizers.",
//       "Harvest mature rhizomes.",
//       "Dry and store.",
//     ],

//     /// 🌿 BHINDI
//     "Bhindi": [
//       "Prepare soil.",
//       "Sow seeds.",
//       "Apply fertilizers.",
//       "Irrigate regularly.",
//       "Control weeds.",
//       "Monitor pests.",
//       "Apply nutrients.",
//       "Harvest tender pods.",
//       "Repeat harvesting.",
//       "Store properly.",
//     ],

//     /// 🌱 SPINACH
//     "Spinach": [
//       "Prepare soil.",
//       "Sow seeds.",
//       "Apply compost.",
//       "Irrigate regularly.",
//       "Control weeds.",
//       "Monitor pests.",
//       "Apply nutrients.",
//       "Harvest leaves.",
//       "Continue harvesting.",
//       "Store fresh.",
//     ],

//     /// 🎃 PUMPKIN
//     "Pumpkin": [
//       "Prepare soil.",
//       "Sow seeds.",
//       "Apply manure.",
//       "Irrigate regularly.",
//       "Control weeds.",
//       "Monitor pests.",
//       "Apply fertilizers.",
//       "Support vines.",
//       "Harvest mature pumpkins.",
//       "Store properly.",
//     ],

//     /// 🍆 EGGPLANT
//     "Eggplant": [
//       "Raise seedlings.",
//       "Transplant plants.",
//       "Apply fertilizers.",
//       "Irrigate regularly.",
//       "Control weeds.",
//       "Monitor pests.",
//       "Apply nutrients.",
//       "Harvest fruits.",
//       "Repeat harvesting.",
//       "Store properly.",
//     ],

//     /// 🥕 CARROT
//     "Carrot": [
//       "Prepare loose soil.",
//       "Sow seeds.",
//       "Apply compost.",
//       "Irrigate regularly.",
//       "Thin plants.",
//       "Control weeds.",
//       "Monitor pests.",
//       "Apply nutrients.",
//       "Harvest roots.",
//       "Store properly.",
//     ],

//     /// 🌿 RADISH
//     "Radish": [
//       "Prepare soil.",
//       "Sow seeds.",
//       "Irrigate regularly.",
//       "Apply compost.",
//       "Control weeds.",
//       "Monitor pests.",
//       "Thin plants.",
//       "Harvest mature roots.",
//       "Wash roots.",
//       "Store properly.",
//     ],

//     /// 🍓 STRAWBERRY
//     "Strawberry": [
//       "Prepare raised beds.",
//       "Plant runners.",
//       "Irrigate regularly.",
//       "Apply fertilizers.",
//       "Mulch soil.",
//       "Control pests.",
//       "Monitor diseases.",
//       "Support fruiting.",
//       "Harvest ripe berries.",
//       "Store in cool place.",
//     ],

//     /// 🍋 LEMON
//     "Lemon": [
//       "Plant saplings.",
//       "Prepare pits.",
//       "Irrigate regularly.",
//       "Apply manure.",
//       "Prune branches.",
//       "Control pests.",
//       "Apply fertilizers.",
//       "Manage flowering.",
//       "Harvest mature fruits.",
//       "Store properly.",
//     ],

//     /// 🌱 PEAS
//     "Peas": [
//       "Prepare soil.",
//       "Sow seeds.",
//       "Apply compost.",
//       "Irrigate regularly.",
//       "Provide support.",
//       "Control weeds.",
//       "Monitor pests.",
//       "Apply nutrients.",
//       "Harvest pods.",
//       "Repeat harvesting.",
//     ],
//   };
// }
