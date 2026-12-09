import SwiftUI

struct Story: Hashable {
    struct Page: Hashable {
        /// Where the page's picture takes place.
        enum Setting { case meadow, home, night, snow }

        let pictures: [String]
        let text: String
        var setting = Setting.meadow
    }

    let title: String
    let cover: String
    let color: Color
    let pages: [Page]
    var language = "en-US"
    /// One easy question at the end, answered by tapping a picture: talking about a story while reading it builds
    /// words and understanding (dialogic reading).
    var question: Question?

    struct Question: Hashable {
        let text: String
        let answer: String
        let others: [String]
    }

    static let all = [
        // Coco's friends: Sprinkle the unicorn and Bolt the robot (drawn in Art/coloring.py)
        Story(title: "Coco and Sprinkle the Unicorn", cover: "sprinkle", color: Color(red: 0.71, green: 0.48, blue: 0.88), pages: [
            Page(pictures: ["crocodile", "rainbow"], text: "One day, Coco saw a rainbow. At the end of the rainbow was a little unicorn!"),
            Page(pictures: ["sprinkle", "sparkles"], text: "Hi! I am Sprinkle! said the unicorn. Her horn went TWINKLE, TWINKLE!"),
            Page(pictures: ["sprinkle", "face-sad"], text: "But Sprinkle was sad. I lost my sparkle! she said. Coco said, I will help you!"),
            Page(pictures: ["crocodile", "star"], text: "They looked high and low. They found a shiny star. Is this your sparkle?"),
            Page(pictures: ["sprinkle", "heart"], text: "No, said Sprinkle. But when you help me, I feel sparkly inside! WHOOSH! Her horn glowed again."),
            Page(pictures: ["crocodile", "sprinkle"], text: "Now Coco and Sprinkle are best friends. And friends make everything sparkle!"),
        ], question: .init(text: "Who did Coco find at the end of the rainbow?", answer: "sprinkle", others: ["bolt", "dog"])),
        Story(title: "Bolt Builds a Bridge", cover: "bolt", color: Color(red: 0.36, green: 0.66, blue: 0.7), pages: [
            Page(pictures: ["bolt", "sun"], text: "BEEP BOOP! This is Bolt the robot. Bolt loves to build things."),
            Page(pictures: ["crocodile", "river"], text: "Coco wanted to cross the river, but there was no bridge. Oh no!"),
            Page(pictures: ["bolt", "bricks"], text: "Bolt said, I can help! Let us make a plan. First the big blocks, then the long plank."),
            Page(pictures: ["sticks", "bricks"], text: "CLANK! CLANK! Bolt and Coco built and built."),
            Page(pictures: ["bolt", "crocodile"], text: "Ta-da! A bridge! Coco walked across. STOMP! STOMP!"),
            Page(pictures: ["bolt", "heart"], text: "Thank you, Bolt! BEEP BOOP, said Bolt. Building is more fun with a friend!"),
        ], question: .init(text: "Who loves to build things?", answer: "bolt", others: ["sprinkle", "cat"])),
        // Coco's own superhero, kind and helpful; the loud words zoom.
        Story(title: "Super Coco Saves the Day", cover: "super-coco", color: Color(red: 0.91, green: 0.4, blue: 0.43), pages: [
            Page(pictures: ["super-coco", "sun"], text: "Coco has a secret. When a friend needs help, she puts on her cape and mask. Ta-da! She is SUPER COCO!"),
            Page(pictures: ["cat", "tree"], text: "Oh no! A little kitty is stuck in a tall tree. MEOW! MEOW!"),
            Page(pictures: ["super-coco", "wind"], text: "Super Coco flies up, up, up. WHOOSH!"),
            Page(pictures: ["cat", "house"], text: "She carries the kitty home, safe and sound. Purr, purr!"),
            Page(pictures: ["balloon", "girl"], text: "Then a red balloon floats away. Super Coco zooms and catches it. ZOOM!"),
            Page(pictures: ["super-coco", "heart"], text: "Being a hero means being kind and helping friends. You can be a helper too!"),
        ], question: .init(text: "Who was stuck in the tree?", answer: "cat", others: ["dog", "duck"])),
        // An original Christmas countdown with Coco and Mochi; the counting words are loud words that zoom.
        Story(title: "Coco's Christmas Countdown", cover: "xmas-tree", color: Color(red: 0.36, green: 0.66, blue: 0.4), pages: [
            Page(pictures: ["xmas-tree", "crocodile"], text: "FIVE more sleeps to Christmas! Coco and Mochi put up a big green tree. Twinkle, twinkle!", setting: .home),
            Page(pictures: ["gingerbread", "cookie"], text: "FOUR more sleeps! They bake gingerbread cookies. Coco eats one... then two... CRUNCH! Oops!", setting: .home),
            Page(pictures: ["snowman", "dog"], text: "THREE more sleeps! Snow falls. Coco and Mochi make a snowman with a carrot nose. Brrr!", setting: .snow),
            Page(pictures: ["stocking", "dog"], text: "TWO more sleeps! Coco hangs up a stocking for everyone. Even one for Mochi! WOOF!", setting: .home),
            Page(pictures: ["cookie", "milk", "sleep"], text: "ONE more sleep! Coco leaves cookies and milk for Santa and goes to bed. Shh!", setting: .night),
            Page(pictures: ["present", "xmas-tree"], text: "It is Christmas morning! Presents under the tree! Coco shouts, HO HO HOLY GUACAMOLE!", setting: .home),
            Page(pictures: ["crocodile", "heart"], text: "The best present of all is being together. Merry Christmas! ¡Feliz Navidad!", setting: .home),
        ], question: .init(text: "What did Coco and Mochi make in the snow?", answer: "snowman", others: ["present", "cookie"])),
        // Coco's own princess friends (Customers.swift), in an original fairy tale with loud words to read.
        Story(title: "Princess Marisol's Crown", cover: "marisol", color: Color(red: 0.95, green: 0.62, blue: 0.3), pages: [
            Page(pictures: ["marisol", "flag-dr"], text: "Princess Marisol lived in the Dominican Republic, by the sea. She had a sparkly gold crown with a Bayahíbe rose."),
            Page(pictures: ["crown", "wind"], text: "One windy day, WHOOSH! The wind blew her crown away!"),
            Page(pictures: ["crocodile", "marisol"], text: "Coco said, Do not worry, Princess Marisol! We will find it!"),
            Page(pictures: ["gem", "sea"], text: "They looked by the sea. Princess Pearl popped up from a wave. SPLASH! Not here!"),
            Page(pictures: ["moon", "star"], text: "Princess Luna looked up at the stars. I see something shiny in that tree!", setting: .night),
            Page(pictures: ["tree", "crown"], text: "Coco climbed up, up, up and... BOING! She got the crown!"),
            Page(pictures: ["marisol", "cake", "balloon"], text: "¡Gracias, Coco! said Princess Marisol. Then Marisol, Luna, Pearl and Ruby danced merengue at a big party. YAY!"),
        ], question: .init(text: "What did the wind blow away?", answer: "crown", others: ["cake", "star"])),
        // An original silly book where the book itself is "dangerous", full of big fun sound words to read
        // (BOOM! BOO! POP!); words in capitals are loud words that zoom and wobble when her finger reaches them.
        Story(title: "Coco's Dangerous Book", cover: "crocodile", color: Color(red: 0.91, green: 0.4, blue: 0.43), pages: [
            Page(pictures: ["crocodile", "book"], text: "Uh oh! This book is DANGEROUS. Coco says, do not turn the page!"),
            Page(pictures: ["balloon", "sparkles"], text: "You turned the page! A big red balloon goes up, up, up... POP!"),
            Page(pictures: ["bee", "face-shock"], text: "A bee! BUZZ! BUZZ! Hold still. It just wants to say hi."),
            Page(pictures: ["lightning", "wind"], text: "The wind blows, WHOOSH! The sky flashes, BOOM!"),
            Page(pictures: ["moon", "crocodile"], text: "It gets dark. Who is behind the moon? BOO! It is just Coco! Hee hee!", setting: .night),
            Page(pictures: ["sea", "fish"], text: "Here comes a big wave. SPLASH! Now the book is all wet!"),
            Page(pictures: ["crocodile", "heart"], text: "Phew! You were so brave. Do you want to read the DANGEROUS book again?"),
        ], question: .init(text: "What went POP?", answer: "balloon", others: ["bee", "moon"])),
        Story(title: "The Three Little Pigs", cover: "pig", color: .pink, pages: [
            Page(pictures: ["pig", "pig", "pig"], text: "Three little pigs went out to build three little houses."),
            Page(pictures: ["wheat", "house"], text: "The first pig built a house of straw."),
            Page(pictures: ["sticks", "house"], text: "The second pig built a house of sticks."),
            Page(pictures: ["bricks", "house"], text: "The third pig built a house of bricks."),
            Page(pictures: ["wolf", "wind"], text: "The big bad wolf huffed and puffed and blew the straw and stick houses down!"),
            Page(pictures: ["bricks", "pig", "pig", "pig"], text: "But he could not blow down the brick house. The three pigs were safe!"),
        ], question: .init(text: "Which house did the wolf not blow down?", answer: "bricks", others: ["wheat", "sticks"])),
        Story(title: "Goldilocks and the Three Bears", cover: "bear", color: .orange, pages: [
            Page(pictures: ["girl", "tree"], text: "Goldilocks went for a walk in the woods."),
            Page(pictures: ["house"], text: "She found a little house. Nobody was home."),
            Page(pictures: ["bowl", "bowl", "bowl"], text: "She tried three bowls of porridge. This one is just right!", setting: .home),
            Page(pictures: ["chair", "chair", "chair"], text: "She tried three chairs. This one is just right!", setting: .home),
            Page(pictures: ["bed", "sleep"], text: "She tried three beds and fell fast asleep.", setting: .home),
            Page(pictures: ["bear", "bear", "bear"], text: "The three bears came home! Goldilocks woke up and ran all the way home.", setting: .home),
        ], question: .init(text: "Who came home and found Goldilocks?", answer: "bear", others: ["wolf", "pig"])),
        Story(title: "The Tortoise and the Hare", cover: "turtle", color: .green, pages: [
            Page(pictures: ["rabbit", "turtle"], text: "Hare was fast. Tortoise was slow."),
            Page(pictures: ["flag"], text: "Let's have a race, said Hare."),
            Page(pictures: ["rabbit", "sleep", "tree"], text: "Hare ran far ahead and took a nap under a tree."),
            Page(pictures: ["turtle", "footprints"], text: "Tortoise kept going, slow and steady."),
            Page(pictures: ["turtle", "trophy"], text: "Tortoise won the race! Slow and steady wins."),
        ], question: .init(text: "Who won the race?", answer: "turtle", others: ["rabbit", "fox"])),
        Story(title: "The Little Red Hen", cover: "hen", color: .red, pages: [
            Page(pictures: ["hen", "wheat"], text: "The little red hen found some wheat."),
            Page(pictures: ["dog", "cat", "duck"], text: "Who will help me plant it? Not I, said the dog, the cat, and the duck."),
            Page(pictures: ["sprout", "sun"], text: "So she planted it all by herself. The wheat grew tall."),
            Page(pictures: ["bread"], text: "She baked the wheat into bread.", setting: .home),
            Page(pictures: ["dog", "cat", "duck", "bread"], text: "Who will help me eat it? I will, said the dog, the cat, and the duck.", setting: .home),
            Page(pictures: ["hen", "chick", "bread"], text: "No, said the hen. My chicks and I will eat it!", setting: .home),
        ], question: .init(text: "Who planted the wheat?", answer: "hen", others: ["dog", "cat"])),
        Story(title: "The Gingerbread Man", cover: "gingerbread", color: Color(red: 0.8, green: 0.52, blue: 0.3), pages: [
            Page(pictures: ["grandma", "fire"], text: "A little old woman baked a gingerbread man.", setting: .home),
            Page(pictures: ["gingerbread", "footprints"], text: "He jumped up and ran away! Run, run, as fast as you can!"),
            Page(pictures: ["cow", "horse", "gingerbread"], text: "The cow and the horse chased him. You can't catch me, I'm the gingerbread man!"),
            Page(pictures: ["river", "fox"], text: "He came to a river. A sly fox said, hop on my back!"),
            Page(pictures: ["gingerbread", "house"], text: "But the gingerbread man jumped to the other side and ran all the way home!"),
        ], question: .init(text: "Who said hop on my back?", answer: "fox", others: ["cow", "horse"])),
        Story(title: "Little Red Riding Hood", cover: "girl", color: Color(red: 0.86, green: 0.25, blue: 0.3), pages: [
            Page(pictures: ["girl", "grandma"], text: "Little Red Riding Hood went to visit her grandma."),
            Page(pictures: ["girl", "flower", "tree"], text: "She walked through the woods and picked flowers."),
            Page(pictures: ["wolf", "tree"], text: "A big bad wolf saw her. Where are you going? he asked."),
            Page(pictures: ["wolf", "bed"], text: "The wolf ran to grandma's house and hid in her bed.", setting: .home),
            Page(pictures: ["girl", "wolf"], text: "Grandma, what big eyes you have! All the better to see you with!", setting: .home),
            Page(pictures: ["girl", "grandma", "heart"], text: "A woodcutter chased the wolf away, and they all had a big hug.", setting: .home),
        ], question: .init(text: "Who was hiding in grandma's bed?", answer: "wolf", others: ["grandma", "girl"])),
        Story(title: "The Lion and the Mouse", cover: "lion", color: Color(red: 0.93, green: 0.7, blue: 0.3), pages: [
            Page(pictures: ["lion", "sleep"], text: "A big lion was sleeping in the sun."),
            Page(pictures: ["mouse", "lion"], text: "A little mouse ran over his nose and woke him up!"),
            Page(pictures: ["lion", "mouse"], text: "Please let me go, said the mouse. One day I will help you."),
            Page(pictures: ["lion", "web"], text: "Then the lion got stuck in a hunter's net."),
            Page(pictures: ["mouse", "web"], text: "The little mouse chewed and chewed the ropes."),
            Page(pictures: ["lion", "mouse", "heart"], text: "The lion was free! Little friends can be big helpers."),
        ], question: .init(text: "Who helped the lion get free?", answer: "mouse", others: ["bird", "bear"])),
        Story(title: "Jack and the Beanstalk", cover: "sprout", color: Color(red: 0.4, green: 0.68, blue: 0.4), pages: [
            Page(pictures: ["boy", "cow"], text: "Jack traded his cow for some magic beans."),
            Page(pictures: ["sprout", "moon"], text: "He planted the beans, and they grew up into the sky overnight!", setting: .night),
            Page(pictures: ["boy", "sprout"], text: "Jack climbed up, up, up the beanstalk."),
            Page(pictures: ["house", "footprints"], text: "At the top was a giant's castle. Fee, fi, fo, fum!"),
            Page(pictures: ["hen", "egg"], text: "Jack found a hen that laid golden eggs.", setting: .home),
            Page(pictures: ["boy", "hen", "house"], text: "He climbed down fast and took the hen home to his mom."),
        ], question: .init(text: "What did Jack trade for the magic beans?", answer: "cow", others: ["pig", "horse"])),
        Story(title: "The Boy Who Cried Wolf", cover: "sheep", color: Color(red: 0.55, green: 0.62, blue: 0.85), pages: [
            Page(pictures: ["boy", "sheep"], text: "A boy watched the sheep on a hill."),
            Page(pictures: ["boy", "house"], text: "Wolf! Wolf! he shouted, just for fun. Everyone came running. No wolf!"),
            Page(pictures: ["boy", "sheep"], text: "He did it again. Everyone came running. No wolf!"),
            Page(pictures: ["wolf", "sheep"], text: "Then a real wolf came. Wolf! Wolf! he cried. But nobody came."),
            Page(pictures: ["boy", "heart"], text: "The boy learned to always tell the truth."),
        ], question: .init(text: "What did the boy watch on the hill?", answer: "sheep", others: ["cow", "pig"])),
        Story(title: "Stone Soup", cover: "stone", color: Color(red: 0.6, green: 0.62, blue: 0.66), pages: [
            Page(pictures: ["boy", "house"], text: "A hungry traveler came to a little town. Nobody wanted to share their food."),
            Page(pictures: ["stone", "water", "fire"], text: "So he filled a big pot with water and put in a stone. Stone soup! he said."),
            Page(pictures: ["grandma", "plantain"], text: "Stone soup? said Grandma. It needs a plantain! And she put one in."),
            Page(pictures: ["mom", "sprout"], text: "Mom brought some yummy greens, and Dad brought bread to dip."),
            Page(pictures: ["sancocho", "bowl"], text: "Everyone shared a little, and the soup got bigger and better!"),
            Page(pictures: ["boy", "sancocho", "heart"], text: "They all ate together. When everyone shares, there is enough for all!"),
        ], question: .init(text: "What did the traveler put in the pot first?", answer: "stone", others: ["apple", "ball"])),
        Story(title: "The Ant and the Grasshopper", cover: "grasshopper", color: Color(red: 0.55, green: 0.75, blue: 0.4), pages: [
            Page(pictures: ["ant", "wheat", "sun"], text: "All summer, the little ant worked hard, carrying food to her home."),
            Page(pictures: ["grasshopper", "violin", "sun"], text: "The grasshopper played music all day. Come and play! he said."),
            Page(pictures: ["ant", "wheat"], text: "Not yet, said the ant. First I work, then I play."),
            Page(pictures: ["grasshopper", "wind"], text: "Then winter came. It was cold, and the grasshopper had no food."),
            Page(pictures: ["ant", "grasshopper", "bread"], text: "The kind ant shared her food. Come inside and get warm!", setting: .home),
            Page(pictures: ["ant", "grasshopper", "violin"], text: "Next summer, they worked together, and then they played music together!"),
        ], question: .init(text: "Who worked hard all summer?", answer: "ant", others: ["grasshopper", "bee"])),
        Story(title: "The Elves and the Shoemaker", cover: "elf", color: Color(red: 0.85, green: 0.4, blue: 0.42), pages: [
            Page(pictures: ["grandpa", "sneakers"], text: "A kind old shoemaker made shoes all day, but he was very tired.", setting: .home),
            Page(pictures: ["moon", "elf", "elf"], text: "One night, two tiny elves came in and made shoes for him!", setting: .night),
            Page(pictures: ["grandpa", "boots", "heels"], text: "In the morning, he found beautiful new shoes. Wow!", setting: .home),
            Page(pictures: ["elf", "elf", "sneakers"], text: "Every night, the little elves came back to help.", setting: .night),
            Page(pictures: ["grandma", "tshirt", "heart"], text: "Let's say thank you! said his wife. She sewed them tiny clothes.", setting: .home),
            Page(pictures: ["elf", "elf", "tshirt"], text: "The elves put on their new clothes and danced. Thank you, thank you!", setting: .night),
        ], question: .init(text: "Who helped the shoemaker at night?", answer: "elf", others: ["cat", "bear"])),
    ]

    /// Retold in simple Spanish. Juan Bobo and La Ciguapa come from Dominican folklore;
    /// La Cucarachita Martina is told all over the Spanish-speaking Caribbean. Los pollitos dicen is the song every
    /// grandparent knows; Los zapaticos de rosa is retold from José Martí's poem (Cuba); Tío Conejo y Tío Tigre come
    /// from Venezuela and the Caribbean.
    static let spanish = [
        Story(title: "La Cucarachita Martina", cover: "bow", color: Color(red: 0.95, green: 0.47, blue: 0.6), pages: [
            Page(pictures: ["broom", "coin"], text: "La Cucarachita Martina barría su casa y encontró una moneda.", setting: .home),
            Page(pictures: ["bow"], text: "Con la moneda compró una cinta roja y se puso muy bonita.", setting: .home),
            Page(pictures: ["dog"], text: "Pasó el perro y le dijo: ¿Te casas conmigo? Guau, guau. ¡No, que me asustas!"),
            Page(pictures: ["cat"], text: "Pasó el gato y le dijo: ¿Te casas conmigo? Miau, miau. ¡No, que me asustas!"),
            Page(pictures: ["mouse"], text: "Pasó el Ratoncito Pérez: ¿Te casas conmigo? Chuí, chuí. ¡Sí, qué voz tan dulce!"),
            Page(pictures: ["mouse", "heart", "bow"], text: "Martina y el Ratoncito Pérez se casaron y fueron muy felices.", setting: .home),
        ], language: "es-MX"),
        Story(title: "Juan Bobo y la puerca", cover: "pig", color: Color(red: 0.95, green: 0.62, blue: 0.3), pages: [
            Page(pictures: ["boy", "pig"], text: "Juan Bobo vivía con su mamá y una puerca."),
            Page(pictures: ["church", "mom"], text: "Un domingo, mamá se fue a misa. Juan, cuida la puerca."),
            Page(pictures: ["pig-sad"], text: "La puerca quería ir a misa también."),
            Page(pictures: ["gown", "necklace", "pig"], text: "Juan Bobo le puso el vestido de mamá y un collar muy lindo.", setting: .home),
            Page(pictures: ["pig", "wind", "mud"], text: "La puerca salió corriendo y se metió en el lodo."),
            Page(pictures: ["mom-laugh"], text: "Mamá llegó y se rió mucho. ¡Ay, Juan Bobo!", setting: .home),
        ], language: "es-MX"),
        Story(title: "La Ciguapa del bosque", cover: "moon", color: Color(red: 0.36, green: 0.62, blue: 0.5), pages: [
            Page(pictures: ["mountain", "tree", "moon"], text: "En las montañas vive la Ciguapa, con su pelo largo y negro.", setting: .night),
            Page(pictures: ["footprints"], text: "Tiene los pies al revés. Cuando camina para adelante, sus huellas van para atrás."),
            Page(pictures: ["girl", "footprints"], text: "Una niña vio unas huellas en el bosque y las siguió."),
            Page(pictures: ["cottage"], text: "¡Las huellas la llevaron de vuelta a su casa!"),
            Page(pictures: ["bird", "tree", "river"], text: "La Ciguapa cuida el bosque, los pájaros y los ríos."),
            Page(pictures: ["moon", "star", "sleep"], text: "Si cuidamos el bosque, la Ciguapa sonríe. ¡Buenas noches!", setting: .night),
        ], language: "es-MX"),
        Story(title: "El Ratón Pérez", cover: "tooth", color: Color(red: 0.55, green: 0.6, blue: 0.9), pages: [
            Page(pictures: ["avery", "tooth"], text: "A Avery se le cayó un diente. ¡Qué emoción!", setting: .home),
            Page(pictures: ["tooth", "bed"], text: "Lo puso debajo de la almohada y se fue a dormir.", setting: .home),
            Page(pictures: ["mouse", "moon", "star"], text: "De noche llegó el Ratón Pérez, chiquito y elegante.", setting: .night),
            Page(pictures: ["mouse", "tooth"], text: "Tomó el diente con mucho cuidado. ¡Shh, sin hacer ruido!", setting: .home),
            Page(pictures: ["mouse", "coin"], text: "Y dejó una moneda brillante debajo de la almohada.", setting: .home),
            Page(pictures: ["avery", "coin", "sparkles"], text: "Por la mañana, Avery encontró la moneda. ¡Gracias, Ratón Pérez!", setting: .home),
        ], language: "es-MX"),
        Story(title: "Medio Pollito", cover: "chick", color: Color(red: 0.96, green: 0.76, blue: 0.3), pages: [
            Page(pictures: ["hen", "chick"], text: "Había una vez un pollito con un ala y una pata. Se llamaba Medio Pollito."),
            Page(pictures: ["chick", "crown"], text: "Un día dijo: ¡Me voy a ver al rey! Y salió saltando, pata, pata."),
            Page(pictures: ["chick", "river"], text: "El río le dijo: ¡Ayúdame, quítame estas ramas! Y Medio Pollito lo ayudó."),
            Page(pictures: ["chick", "fire"], text: "El fuego le dijo: ¡Ayúdame, dame un palito! Y Medio Pollito lo ayudó."),
            Page(pictures: ["chick", "wind", "tree"], text: "El viento le dijo: ¡Ayúdame a salir del árbol! Y Medio Pollito lo ayudó."),
            Page(pictures: ["chick", "crown", "heart"], text: "Cuando el pollito necesitó ayuda, el río, el fuego y el viento lo ayudaron a él. ¡Qué lindo es ayudar!"),
        ], language: "es-MX"),
        Story(title: "El Gallo de Bodas", cover: "rooster", color: Color(red: 0.85, green: 0.42, blue: 0.3), pages: [
            Page(pictures: ["rooster", "cake"], text: "El gallo iba muy elegante a la boda de su tío."),
            Page(pictures: ["rooster", "mud"], text: "En el camino vio un maíz en el lodo. Pico, pico, ¡y se ensució el pico!"),
            Page(pictures: ["rooster", "sprout"], text: "Hierba, ¿me limpias el pico? Y la hierba dijo: ¡Ahora no!"),
            Page(pictures: ["rooster", "sheep"], text: "Oveja, ¿me ayudas? Y la oveja dijo: ¡Ahora no!"),
            Page(pictures: ["rooster", "sun"], text: "Sol, ¿me ayudas tú? ¡Claro que sí! dijo el sol, y secó el lodo."),
            Page(pictures: ["rooster", "party", "heart"], text: "Con el pico limpio, el gallo llegó a la boda y cantó: ¡Quiquiriquí!"),
        ], language: "es-MX"),
        Story(title: "Los pollitos dicen", cover: "hen", color: Color(red: 0.98, green: 0.8, blue: 0.35), pages: [
            Page(pictures: ["chick", "chick", "chick"], text: "Los pollitos dicen pío, pío, pío,"),
            Page(pictures: ["chick", "wind"], text: "cuando tienen hambre, cuando tienen frío."),
            Page(pictures: ["hen", "wheat"], text: "La gallina busca el maíz y el trigo,"),
            Page(pictures: ["hen", "chick", "heart"], text: "les da la comida y les presta abrigo."),
            Page(pictures: ["hen", "chick"], text: "Bajo sus dos alas, acurrucaditos,", setting: .home),
            Page(pictures: ["chick", "sleep", "moon"], text: "duermen los pollitos hasta el otro día.", setting: .night),
        ], language: "es-MX"),
        Story(title: "Los zapaticos de rosa", cover: "flats", color: Color(red: 0.96, green: 0.6, blue: 0.72), pages: [
            Page(pictures: ["girl", "sunhat", "sun"], text: "Hay sol bueno y mar de espuma. Pilar quiere ir a la playa con su sombrero nuevo."),
            Page(pictures: ["flats", "heart"], text: "Y lleva sus zapaticos de rosa, ¡los más lindos que tiene!"),
            Page(pictures: ["girl", "sea"], text: "En la playa, Pilar juega con la arena y el mar."),
            Page(pictures: ["girl", "sleep"], text: "Allí ve a una niña enferma que no tiene zapatos."),
            Page(pictures: ["girl", "flats", "heart"], text: "Pilar le da sus zapaticos de rosa. ¡Para que no tengas frío en los pies!"),
            Page(pictures: ["mom", "girl", "heart"], text: "Su mamá la abraza. Dar con cariño es lo más lindo que hay.", setting: .home),
        ], language: "es-MX"),
        Story(title: "Tío Conejo y Tío Tigre", cover: "tiger", color: Color(red: 0.95, green: 0.6, blue: 0.25), pages: [
            Page(pictures: ["rabbit", "tiger"], text: "Tío Tigre tenía mucha hambre y quería comerse a Tío Conejo."),
            Page(pictures: ["rabbit", "wind"], text: "¡Cuidado, Tío Tigre! dijo Tío Conejo. ¡Viene un viento muy fuerte!"),
            Page(pictures: ["tiger", "tree"], text: "¡Ay! ¿Qué hago? dijo el tigre. Te amarro a este árbol, dijo el conejo, y así no te lleva el viento."),
            Page(pictures: ["tiger", "tree", "rabbit"], text: "Tío Conejo amarró al tigre al árbol, bien fuerte."),
            Page(pictures: ["rabbit", "sprout"], text: "Y se fue saltando. ¡Adiós, Tío Tigre! No vino ningún viento."),
            Page(pictures: ["tiger", "rabbit", "heart"], text: "Más tarde soltaron al tigre, y aprendió a no molestar a los más pequeños. ¡Tío Conejo fue el más listo!"),
        ], language: "es-MX"),
    ]
}

/// A bookshelf: pick a book and it opens.
struct StoriesView: View {
    private let columns = [GridItem(.adaptive(minimum: 150 * uiScale), spacing: 0)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18 * uiScale) {
                shelf {
                    ForEach(Story.all, id: \.title) { story in
                        book(story.cover, story.title, story.color) { StoryReader(story: story) }
                    }
                    book("cat", "Sound it out: cat, dog, pig", .teal, title: "Sound it out") { ReadingView() }
                }

                HStack(spacing: 10 * uiScale) {
                    Text("Cuentos en español")
                    Picture("flag-dr", size: 40 * uiScale)
                }
                .font(.kid(28))
                .foregroundStyle(Color.outline)
                .padding(.top, 12 * uiScale)

                shelf {
                    ForEach(Story.spanish, id: \.title) { story in
                        book(story.cover, story.title, story.color, language: story.language) { StoryReader(story: story) }
                    }
                }
            }
            .padding(20 * uiScale)
        }
        .background(Scenery(.library).ignoresSafeArea())
    }

    /// Books standing in rows, each row on a wooden shelf.
    private func shelf<Books: View>(@ViewBuilder books: () -> Books) -> some View {
        LazyVGrid(columns: columns, spacing: 22 * uiScale) { books() }
    }

    private func book<Destination: View>(
        _ cover: String, _ name: String, _ color: Color, title: String = "", language: String = "en-US",
        @ViewBuilder destination: () -> Destination
    ) -> some View {
        VStack(spacing: 0) {
            NavigationLink {
                destination()
                    .navigationTitle(title)
            } label: {
                BookCover(title: name, picture: cover, color: color)
                    .padding(.horizontal, 14 * uiScale)
            }
            .buttonStyle(SquishyButtonStyle())
            .simultaneousGesture(TapGesture().onEnded { Speaker.shared.say(language == "en-US" ? Speaker.book + name : name, language: language) })
            .accessibilityLabel(name)

            // This cell's piece of the shelf; side by side they make one plank.
            Rectangle()
                .fill(LinearGradient(colors: [Color(red: 0.8, green: 0.6, blue: 0.42), Color(red: 0.66, green: 0.47, blue: 0.32)], startPoint: .top, endPoint: .bottom))
                .frame(height: 16 * uiScale)
                .overlay(alignment: .top) { Rectangle().fill(Color.outline.opacity(0.6)).frame(height: 2.5 * uiScale) }
                .overlay(alignment: .bottom) { Rectangle().fill(Color.outline.opacity(0.6)).frame(height: 2.5 * uiScale) }
        }
    }
}

/// A book standing on the shelf: a colored cover with a spine, its picture and its title.
private struct BookCover: View {
    let title: String
    let picture: String
    let color: Color

    var body: some View {
        let shape = UnevenRoundedRectangle(topLeadingRadius: 4 * uiScale, bottomLeadingRadius: 4 * uiScale,
                                           bottomTrailingRadius: 14 * uiScale, topTrailingRadius: 14 * uiScale)
        VStack(spacing: 8 * uiScale) {
            Picture(picture, size: 72 * uiScale)
                .padding(8 * uiScale)
                .background(.white.opacity(0.85), in: Circle())
            Text(title)
                .font(.kid(17))
                .foregroundStyle(.white)
                .shadow(color: Color.outline.opacity(0.5), radius: 0, x: 1.5, y: 1.5)
                .multilineTextAlignment(.center)
                .lineLimit(3)
                .minimumScaleFactor(0.7)
        }
        .padding(.leading, 20 * uiScale)
        .padding(.trailing, 10 * uiScale)
        .padding(.vertical, 14 * uiScale)
        .frame(maxWidth: .infinity, minHeight: 200 * uiScale)
        .background(color)
        .overlay(alignment: .leading) {
            // The spine, with a gold line down it.
            Rectangle().fill(.black.opacity(0.18)).frame(width: 13 * uiScale)
                .overlay(alignment: .trailing) { Rectangle().fill(Color(red: 1.0, green: 0.85, blue: 0.45)).frame(width: 2.5 * uiScale) }
        }
        .clipShape(shape)
        .overlay(shape.stroke(Color.outline, lineWidth: 2.5 * uiScale))
        .shadow(color: Color.outline.opacity(0.25), radius: 0, x: 4 * uiScale, y: 3 * uiScale)
    }
}

/// A page's picture: its drawings standing in a little scene, with the sun, moon and stars up in the sky.
private struct StoryScene: View {
    let page: Story.Page
    private static let sky: Set<String> = ["sun", "moon", "star", "sleep"]
    /// People stand in the scene head to toe (their face pictures alone looked like floating heads), children a
    /// little shorter than grown-ups. Art/people.py draws them.
    private static let people: [String: CGFloat] = ["girl": 0.85, "boy": 0.85, "mom": 1, "mom-laugh": 1, "dad": 1, "grandma": 1, "grandpa": 1]

    var body: some View {
        GeometryReader { geo in
            let ground = page.pictures.filter { !Self.sky.contains($0) }
            let up = page.pictures.filter { Self.sky.contains($0) }
            let size = min(geo.size.height * 0.55, geo.size.width * 0.92 / CGFloat(max(1, ground.count)))
            ZStack {
                backdrop
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                HStack(alignment: .bottom, spacing: size * 0.04) {
                    ForEach(Array(ground.enumerated()), id: \.offset) { index, name in
                        let scale: CGFloat = index == 0 ? 1 : 0.86
                        if let height = Self.people[name] {
                            Picture(name + "-full", size: size * scale * 1.15 * height)
                        } else {
                            Picture(name, size: size * scale)
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                .padding(.bottom, geo.size.height * 0.07)
                HStack(spacing: 6 * uiScale) {
                    ForEach(Array(up.enumerated()), id: \.offset) { _, name in
                        Picture(name, size: geo.size.height * 0.22)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                .padding(geo.size.height * 0.05)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 12 * uiScale, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 12 * uiScale, style: .continuous).strokeBorder(Color.outline, lineWidth: 2.5 * uiScale))
    }

    @ViewBuilder private var backdrop: some View {
        switch page.setting {
        case .meadow: Scenery(.outdoors)
        case .night: Scenery(.night)
        case .snow: Scenery(.snow)
        case .home: Image("MochiRoom").resizable().scaledToFill()
        }
    }
}

/// Turns a page over from the spine, like a real book.
private struct PageTurn: ViewModifier {
    let angle: Double
    let anchor: UnitPoint

    func body(content: Content) -> some View {
        content.rotation3DEffect(.degrees(angle), axis: (x: 0, y: 1, z: 0), anchor: anchor, perspective: 0.4)
    }
}

extension Story {
    /// Read Together's question for the grown-up on each page, from dialogic reading: ask, listen, then repeat
    /// her answer back with a little more added.
    static func together(page: Int, of count: Int) -> String {
        if page == 0 { return "Ask: What do you see in the picture? Then say her answer back with one more word." }
        if page == count - 1 { return "Ask: What was your favorite part? Why?" }
        if page == count - 2 { return "Ask: What do you think will happen next?" }
        let middle = [
            "Ask: What is happening here?",
            "Ask: How do you think they feel?",
            "Ask: Has something like this ever happened to you?",
            "Point to a word and say it together.",
        ]
        return middle[(page - 1) % middle.count]
    }
}

private struct StoryReader: View {
    let story: Story

    @Environment(\.dismiss) private var dismiss
    @State private var pageIndex = 0
    @State private var turningForward = true
    @State private var frames: [Int: CGRect] = [:]
    @State private var current: Int?
    @State private var isSwiping = false
    /// The question at the end: showing, its pictures in a shuffled order, and the wrong one picked.
    @State private var isAsking = false
    @State private var choices: [String] = []
    @State private var wrongPick: String?
    @State private var shakes = 0
    /// Read Together: a question on each page for the grown-up to ask, for reading out loud together.
    @AppStorage("readTogether") private var isReadingTogether = false

    private var page: Story.Page { story.pages[pageIndex] }
    private var words: [String] { page.text.split(separator: " ").map(String.init) }
    private var isLastPage: Bool { pageIndex == story.pages.count - 1 }
    private static let paperColor = Color(red: 1.0, green: 0.98, blue: 0.93)

    var body: some View {
        GeometryReader { geo in
            // Held sideways the book lies open with two pages; upright, the picture sits above the words.
            let wide = geo.size.width > geo.size.height * 1.05
            VStack(spacing: 16 * uiScale) {
                book(wide: wide)
                    .overlay { if isAsking, let question = story.question { ask(question) } }
                controls
            }
        }
        .padding(16 * uiScale)
        .background(Scenery(.library).ignoresSafeArea())
        // The book is a game screen of its own, on top of the shelf.
        .onAppear {
            Speaker.shared.gameOpened()
            read(story.title)
        }
        .onDisappear { Speaker.shared.gameClosed() }
    }

    private func book(wide: Bool) -> some View {
        let spread = wide ? AnyLayout(HStackLayout(spacing: 0)) : AnyLayout(VStackLayout(spacing: 0))
        // Forward, the new page sweeps in from the right edge to the left, like turning a real page; back, the other way.
        let edge: UnitPoint = turningForward ? .trailing : .leading
        let turn = AnyTransition.asymmetric(
            insertion: .modifier(active: PageTurn(angle: turningForward ? 90 : -90, anchor: edge),
                                 identity: PageTurn(angle: 0, anchor: edge)),
            removal: .opacity)
        return spread {
            Button { read(page.text) } label: {
                StoryScene(page: page)
            }
            .buttonStyle(SquishyButtonStyle())
            .accessibilityLabel("Read this page")
            .padding(18 * uiScale)
            .background(paper(spineAt: wide ? .trailing : .bottom))

            wordsPage
                .padding(26 * uiScale)
                // Upright, the words take only the room they need and the picture gets the rest.
                .frame(maxWidth: .infinity, maxHeight: wide ? .infinity : nil, alignment: .topLeading)
                .background(paper(spineAt: wide ? .leading : .top))
        }
        .id(pageIndex)
        .transition(turn)
        .clipShape(RoundedRectangle(cornerRadius: 8 * uiScale))
        .padding(12 * uiScale)
        .background(story.color, in: RoundedRectangle(cornerRadius: 20 * uiScale, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 20 * uiScale, style: .continuous).strokeBorder(Color.outline, lineWidth: 3 * uiScale))
        .shadow(color: Color.outline.opacity(0.25), radius: 10 * uiScale, y: 6 * uiScale)
    }

    /// Cream paper that darkens toward the spine.
    private func paper(spineAt edge: Edge) -> some View {
        let (from, to): (UnitPoint, UnitPoint) = switch edge {
        case .leading: (.leading, UnitPoint(x: 0.12, y: 0.5))
        case .trailing: (.trailing, UnitPoint(x: 0.88, y: 0.5))
        case .top: (.top, UnitPoint(x: 0.5, y: 0.12))
        case .bottom: (.bottom, UnitPoint(x: 0.5, y: 0.88))
        }
        return Self.paperColor
            .overlay(LinearGradient(colors: [.black.opacity(0.13), .clear], startPoint: from, endPoint: to))
    }

    private var wordsPage: some View {
        VStack(alignment: .leading, spacing: 20 * uiScale) {
            FlowLayout(spacing: FlowLayout.wordSpacing, lineSpacing: FlowLayout.lineSpacing) {
                ForEach(Array(words.enumerated()), id: \.offset) { index, word in
                    let loud = Self.isLoud(word)
                    Text(word)
                        .font(.system(size: (loud ? 46 : 34) * uiScale, weight: loud ? .heavy : .bold, design: .rounded))
                        .foregroundStyle(index == current ? .white : loud ? story.color : Color.outline)
                        .padding(.horizontal, 4 * uiScale)
                        .background(index == current ? story.color : .clear, in: RoundedRectangle(cornerRadius: 8 * uiScale))
                        .background(GeometryReader { geo in
                            Color.clear.preference(key: WordFrames.self, value: [index: geo.frame(in: .named("words"))])
                        })
                        // A loud word zooms and wobbles when her finger reaches it
                        .keyframeAnimator(initialValue: 0.0, trigger: loud && index == current) { content, t in
                            content
                                .scaleEffect(1 + 0.35 * sin(t * .pi))
                                .rotationEffect(.degrees(8 * sin(t * 4 * .pi)))
                        } keyframes: { _ in LinearKeyframe(1.0, duration: 0.5) }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .coordinateSpace(.named("words"))
            .contentShape(Rectangle())
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("Words")
            .onPreferenceChange(WordFrames.self) { frames = $0 }
            .gesture(
                DragGesture(minimumDistance: 0, coordinateSpace: .named("words"))
                    .onChanged { read(at: $0.location) }
                    .onEnded { _ in isSwiping = false }  // the last word stays lit so she can look at it
            )

            if isReadingTogether {
                Label(Story.together(page: pageIndex, of: story.pages.count), systemImage: "person.2.fill")
                    .font(.kid(20))
                    .foregroundStyle(Color.outline)
                    .padding(12 * uiScale)
                    .background(Color(red: 1.0, green: 0.92, blue: 0.55), in: RoundedRectangle(cornerRadius: 14 * uiScale))
                    .accessibilityIdentifier("Ask")
            }

            if pageIndex == 0 {
                Text("Slide your finger under the words")
                    .font(.kid(18))
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var controls: some View {
        HStack {
            pageButton("chevron.left", hidden: pageIndex == 0) { turn(by: -1) }
            Spacer()
            Text("\(pageIndex + 1) / \(story.pages.count)")
                .font(.kid(22))
                .foregroundStyle(Color.outline)
            Button {
                Haptics.tap()
                withAnimation(.spring) { isReadingTogether.toggle() }
            } label: {
                Image(systemName: "person.2.fill")
                    .font(.system(size: 24 * uiScale, weight: .bold))
                    .foregroundStyle(isReadingTogether ? .white : Color.outline)
                    .frame(width: 56 * uiScale, height: 48 * uiScale)
                    .cartoonCard(isReadingTogether ? story.color : .white, cornerRadius: 18 * uiScale)
            }
            .buttonStyle(SquishyButtonStyle())
            .accessibilityLabel("Read Together")
            Spacer()
            if isLastPage {
                pageButton("house.fill", hidden: false) {
                    if let question = story.question, !isAsking {
                        // One question before the end
                        choices = ([question.answer] + question.others).shuffled()
                        withAnimation(.spring) { isAsking = true }
                        read(question.text)
                    } else {
                        finish()
                    }
                }
            } else {
                pageButton("chevron.right", hidden: false) { turn(by: 1) }
            }
        }
    }

    private func pageButton(_ symbol: String, hidden: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 30 * uiScale, weight: .heavy))
                .foregroundStyle(Color.outline)
                .frame(width: 76 * uiScale, height: 64 * uiScale)
                .cartoonCard(.white, cornerRadius: 22 * uiScale)
        }
        .buttonStyle(SquishyButtonStyle())
        .opacity(hidden ? 0 : 1)
        .disabled(hidden)
    }

    /// The question over the book, with three pictures to answer it.
    private func ask(_ question: Story.Question) -> some View {
        VStack(spacing: 20 * uiScale) {
            Button { read(question.text) } label: {
                Label(question.text, systemImage: "speaker.wave.2.fill")
                    .font(.kid(28))
                    .foregroundStyle(Color.outline)
                    .multilineTextAlignment(.center)
            }
            HStack(spacing: 16 * uiScale) {
                ForEach(choices, id: \.self) { choice in
                    Button {
                        if choice == question.answer {
                            Sounds.shared.play(.sparkle)
                            Haptics.success()
                            Speaker.shared.say(Speaker.book + "That's right!", then: Hooray.random)
                            Task {
                                try? await Task.sleep(for: .seconds(2.8))
                                finish()
                            }
                        } else {
                            Haptics.tap()
                            wrongPick = choice
                            shakes += 1
                            read(question.text)
                        }
                    } label: {
                        Picture(choice, size: 90 * uiScale)
                            .frame(width: 110 * uiScale, height: 110 * uiScale)
                            .cartoonCard(.white)
                    }
                    .buttonStyle(SquishyButtonStyle())
                    .phaseAnimator([CGFloat(0), -14, 14, 0], trigger: shakes) { content, x in
                        content.offset(x: choice == wrongPick ? x : 0)
                    } animation: { _ in .linear(duration: 0.08) }
                    .accessibilityLabel(choice)
                }
            }
        }
        .padding(28 * uiScale)
        .cartoonCard(Self.paperColor, cornerRadius: 28 * uiScale)
        .padding(20 * uiScale)
        .transition(.scale.combined(with: .opacity))
    }

    private func finish() {
        read(story.language == "en-US" ? "The end!" : "¡Colorín colorado, este cuento se ha acabado!")
        dismiss()
    }

    /// Reads the word under the finger, or just above it, once per word.
    private func read(at point: CGPoint) {
        let hit = frames.first { _, frame in
            CGRect(
                x: frame.minX - FlowLayout.wordSpacing / 2,
                y: frame.minY,
                width: frame.width + FlowLayout.wordSpacing,
                height: frame.height + FlowLayout.lineSpacing
            ).contains(point)
        }
        // Read each word once per swipe; a new swipe can start on the same word to hear it again.
        guard let index = hit?.key, !(isSwiping && index == current) else { return }
        isSwiping = true
        current = index
        Haptics.tap()
        let word = words[index].trimmingCharacters(in: .punctuationCharacters)
        if Self.isLoud(word) {
            // BOOM! said with gusto, a pop and a buzz
            Sounds.shared.play(.pop)
            Haptics.success()
            read(word.lowercased() + "!")
        } else {
            read(word)
        }
    }

    /// A loud word, written in capitals: BOOM, BOO, POP.
    static func isLoud(_ word: String) -> Bool {
        let letters = word.filter(\.isLetter)
        return letters.count >= 2 && letters == letters.uppercased()
    }

    /// The storyteller reads the English books; Dora reads the Spanish ones.
    private func read(_ text: String) {
        if story.language == "en-US" {
            Speaker.shared.say(Speaker.book + text)
        } else {
            Speaker.shared.say(text, language: story.language)
        }
    }

    private func turn(by delta: Int) {
        Haptics.tap()
        Sounds.shared.play(.pop)
        turningForward = delta > 0
        withAnimation(.easeInOut(duration: 0.45)) {
            pageIndex += delta
            current = nil
        }
    }
}

private struct WordFrames: PreferenceKey {
    static let defaultValue: [Int: CGRect] = [:]

    static func reduce(value: inout [Int: CGRect], nextValue: () -> [Int: CGRect]) {
        value.merge(nextValue()) { $1 }
    }
}

/// Lays words out left to right, wrapping to a new line when the row is full.
struct FlowLayout: Layout {
    static let wordSpacing: CGFloat = 10
    static let lineSpacing: CGFloat = 14

    var spacing: CGFloat
    var lineSpacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        arrange(subviews.map { $0.sizeThatFits(.unspecified) }, width: proposal.width ?? .infinity).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let points = arrange(subviews.map { $0.sizeThatFits(.unspecified) }, width: bounds.width).points
        for (subview, point) in zip(subviews, points) {
            subview.place(at: CGPoint(x: bounds.minX + point.x, y: bounds.minY + point.y), proposal: .unspecified)
        }
    }

    func arrange(_ sizes: [CGSize], width: CGFloat) -> (points: [CGPoint], size: CGSize) {
        var points: [CGPoint] = []
        var x: CGFloat = 0, y: CGFloat = 0, rowHeight: CGFloat = 0, widest: CGFloat = 0
        for size in sizes {
            if x > 0, x + size.width > width {
                x = 0
                y += rowHeight + lineSpacing
                rowHeight = 0
            }
            points.append(CGPoint(x: x, y: y))
            widest = max(widest, x + size.width)
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        return (points, CGSize(width: widest, height: y + rowHeight))
    }
}

#Preview {
    NavigationStack { StoriesView() }
}
