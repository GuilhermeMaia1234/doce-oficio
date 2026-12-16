/* Catálogo do site (PT, EN e ES). Preços em reais.
   Mudou um preço? Altere aqui e também na tabela produto_precos do Supabase. */
window.CATALOGO = [
 {
  "id": "bolo",
  "foto": "bolo-chocolate.webp",
  "cat": "bolos",
  "selo": "hit",
  "nome": {
   "pt": "Bolo de chocolate belga",
   "en": "Belgian chocolate cake",
   "es": "Pastel de chocolate belga"
  },
  "desc": {
   "pt": "Três camadas de massa úmida, recheio de brigadeiro cremoso e cobertura de ganache meio amargo.",
   "en": "Three layers of moist sponge, creamy brigadeiro filling and dark chocolate ganache.",
   "es": "Tres capas de bizcocho húmedo, relleno de brigadeiro cremoso y cobertura de ganache semiamargo."
  },
  "vars": [
   {
    "id": "1kg",
    "r": {
     "pt": "1 kg",
     "en": "1 kg",
     "es": "1 kg"
    },
    "preco": 95
   },
   {
    "id": "2kg",
    "r": {
     "pt": "2 kg",
     "en": "2 kg",
     "es": "2 kg"
    },
    "preco": 180
   },
   {
    "id": "3kg",
    "r": {
     "pt": "3 kg",
     "en": "3 kg",
     "es": "3 kg"
    },
    "preco": 260
   }
  ],
  "sab": [
   {
    "pt": "Chocolate belga",
    "en": "Belgian chocolate",
    "es": "Chocolate belga"
   },
   {
    "pt": "Ninho com frutas vermelhas",
    "en": "Milk cream with berries",
    "es": "Crema de leche con frutos rojos"
   },
   {
    "pt": "Doce de leite com nozes",
    "en": "Dulce de leche with walnuts",
    "es": "Dulce de leche con nueces"
   }
  ]
 },
 {
  "id": "torta",
  "foto": "torta.webp",
  "cat": "tortas",
  "selo": null,
  "nome": {
   "pt": "Torta de frutas vermelhas",
   "en": "Berry tart",
   "es": "Tarta de frutos rojos"
  },
  "desc": {
   "pt": "Massa amanteigada, creme de baunilha e frutas frescas por cima.",
   "en": "Buttery crust, vanilla cream and fresh fruit on top.",
   "es": "Masa de mantequilla, crema de vainilla y fruta fresca encima."
  },
  "vars": [
   {
    "id": "m",
    "r": {
     "pt": "inteira (20 cm)",
     "en": "whole (20 cm)",
     "es": "entera (20 cm)"
    },
    "preco": 110
   },
   {
    "id": "g",
    "r": {
     "pt": "grande (26 cm)",
     "en": "large (26 cm)",
     "es": "grande (26 cm)"
    },
    "preco": 165
   }
  ],
  "sab": []
 },
 {
  "id": "brig",
  "foto": "brigadeiros.webp",
  "cat": "docinhos",
  "selo": null,
  "nome": {
   "pt": "Brigadeiros gourmet",
   "en": "Gourmet brigadeiros",
   "es": "Brigadeiros gourmet"
  },
  "desc": {
   "pt": "Sabores tradicional, pistache e ninho, enrolados à mão no dia.",
   "en": "Classic, pistachio and milk flavors, hand-rolled the same day.",
   "es": "Sabores tradicional, pistacho y leche, enrollados a mano en el día."
  },
  "vars": [
   {
    "id": "12",
    "r": {
     "pt": "12 un.",
     "en": "12 pcs",
     "es": "12 u."
    },
    "preco": 48
   },
   {
    "id": "24",
    "r": {
     "pt": "24 un.",
     "en": "24 pcs",
     "es": "24 u."
    },
    "preco": 90
   },
   {
    "id": "48",
    "r": {
     "pt": "48 un.",
     "en": "48 pcs",
     "es": "48 u."
    },
    "preco": 170
   }
  ],
  "sab": [
   {
    "pt": "Sortidos",
    "en": "Assorted",
    "es": "Surtidos"
   },
   {
    "pt": "Tradicional",
    "en": "Classic",
    "es": "Tradicional"
   },
   {
    "pt": "Pistache",
    "en": "Pistachio",
    "es": "Pistacho"
   },
   {
    "pt": "Ninho",
    "en": "Milk",
    "es": "Leche"
   }
  ]
 },
 {
  "id": "cook",
  "foto": "cookies.webp",
  "cat": "docinhos",
  "selo": "new",
  "nome": {
   "pt": "Cookies recheados",
   "en": "Stuffed cookies",
   "es": "Galletas rellenas"
  },
  "desc": {
   "pt": "Crocantes por fora, macios por dentro, com pedaços de chocolate e flor de sal.",
   "en": "Crispy outside, soft inside, with chocolate chunks and sea salt.",
   "es": "Crujientes por fuera, suaves por dentro, con trozos de chocolate y flor de sal."
  },
  "vars": [
   {
    "id": "6",
    "r": {
     "pt": "6 un.",
     "en": "6 pcs",
     "es": "6 u."
    },
    "preco": 36
   },
   {
    "id": "12",
    "r": {
     "pt": "12 un.",
     "en": "12 pcs",
     "es": "12 u."
    },
    "preco": 68
   }
  ],
  "sab": [
   {
    "pt": "Sortidos",
    "en": "Assorted",
    "es": "Surtidas"
   },
   {
    "pt": "Chocolate com flor de sal",
    "en": "Chocolate with sea salt",
    "es": "Chocolate con flor de sal"
   },
   {
    "pt": "Baunilha com gotas",
    "en": "Vanilla with chips",
    "es": "Vainilla con chispas"
   }
  ]
 },
 {
  "id": "cup",
  "foto": "cupcakes.webp",
  "cat": "bolos",
  "selo": null,
  "nome": {
   "pt": "Cupcakes decorados",
   "en": "Decorated cupcakes",
   "es": "Cupcakes decorados"
  },
  "desc": {
   "pt": "Massa fofinha com buttercream nas cores da sua festa.",
   "en": "Fluffy sponge with buttercream in your party's colors.",
   "es": "Bizcocho esponjoso con buttercream en los colores de tu fiesta."
  },
  "vars": [
   {
    "id": "6",
    "r": {
     "pt": "6 un.",
     "en": "6 pcs",
     "es": "6 u."
    },
    "preco": 54
   },
   {
    "id": "12",
    "r": {
     "pt": "12 un.",
     "en": "12 pcs",
     "es": "12 u."
    },
    "preco": 100
   }
  ],
  "sab": [
   {
    "pt": "Baunilha",
    "en": "Vanilla",
    "es": "Vainilla"
   },
   {
    "pt": "Chocolate",
    "en": "Chocolate",
    "es": "Chocolate"
   },
   {
    "pt": "Red velvet",
    "en": "Red velvet",
    "es": "Red velvet"
   }
  ]
 }
];
