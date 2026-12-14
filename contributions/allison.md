These are Allison's contributions to the group project.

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