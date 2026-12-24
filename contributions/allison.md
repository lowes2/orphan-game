These are Allison's contributions to the group project.

Dec 19, 5:29 PM
+2h

today i worked on my bakery's gui and timing!

i added a global timer which transitions the scenes between night (3d world + orphanage) and day (2d bakery game); the bed also acts as a transporter between the 2
i created a global menu rather than binding several keys to the actions for a cleaner look
i worked on some minor debugging & added an escape key to quit the game (before id have the toggle quit on the godot app to free the mouse cursor)
Dec 17, 9:06 PM

to add to last log: i added some walls to the bakery!! the next step is to get a commissioned artist (& friend) to draw out the floor, walls, and sprites :))

Dec 17, 9:05 PM
+2.9h

lots of progress for the bakery!

i added a wandering state where customers traverse through predefined waypoints as they wait for their order in the bakery
i worked on the orphan feature where orphans can be employed to cause appliances to bake faster
i implemented the primary world transition state, the bed, where, if the player goes to sleep, they then transition to the night scene
Dec 14, 10:22 PM
+1.3h

today i added several features!

I transitioned the game's bakery from 3D to 2D after discussing with my team
I added characters such as customers, which spawn approximately every 8 seconds, and the grandma, which serves as the player
I added an oven for baking both bread and cookies, which uses a timer to automatically increase the baked ingredients. It also features level upgrades to bake faster and options to transfer cookies and bread from the oven to the tray
The attached clip demonstrates a short example of me playing and interacting with the features that I was able to add !
Dec 11, 9:47 PM
+1.3h

today i added 2 features

FOV: i wanted the camera angle to widen as the player was going faster. i added a smoothing constant as well as a sigmoid-style gradual angle shrinking in order to dynamically adjust angle smoothly based on user state.
GUI: some of the health, stamina, and label bars were overlayed onto each other or were quite messy to read. I modified some positions as well as fixed some formatting regarding the health bar & label to get it looking a bit neater (though it is still a work in progress)
Dec 10, 7:40 PM
+1.6h

today I worked on adding a bakery world to the game. this required creating a new 3D scene--separate from our world--which contains an oven which can use a timer to track the bread produced. i also added a feature where the player can purchase upgrades (& price doubles for each level) which can increase baking speed!

Dec 9, 11:31 PM
+0.9h

today I worked on adding a global dictionary to the game system, meaning that items that are added/removed from the game are stored in a global repository. this way, the player & other objects in the game are capable of removing items or adding them to the world.

additionally, I added a new function known as 'drop' which unlike throw (which flings an item across the room) would directly plop it below the player.

Dec 8, 7:49 PM
+3.4h

This is a team project in collaboration with 4 other students from my school. So far, my contributions to the project have been working on the GUI: I have added a working health bar and player health tracking as well as a stamina bar to control how often the player can enter sprint mode. My next steps will be building out the bakery environment where the main part of the game takes place.
