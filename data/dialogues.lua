-- All NPC dialogue data
-- Each dialogue has: intro, quest, success, failure, retry lines
-- NPCs are connected: each one mentions or hints at the next
local Dialogues = {}

Dialogues.intro_breakup = {
    {speaker = "Girlfriend", text = "I'm sorry... I just don't think this is working anymore."},
    {speaker = "Girlfriend", text = "I need some space. It's not you, it's..."},
    {speaker = "", text = "Your heart shatters into 8 pieces..."},
    {speaker = "", text = "The pieces scatter across the village like falling stars."},
    {speaker = "", text = "You feel a hollow ache. But something inside says: get them back."},
    {speaker = "", text = "Maybe by mending your heart, you'll learn something important..."},
    {speaker = "", text = "You notice a glow near the basketball court to the east..."},
}

Dialogues.npc_basketball = {
    intro = {
        {speaker = "Coach Raj", text = "Hey buddy, you look down. I've been there too."},
        {speaker = "Coach Raj", text = "My partner left me two years ago. I was a mess."},
        {speaker = "Coach Raj", text = "But you know what saved me? Basketball!"},
        {speaker = "Coach Raj", text = "The rhythm of the ball, the focus... it clears your mind."},
        {speaker = "Coach Raj", text = "Tell you what -- sink 5 baskets in 30 seconds."},
        {speaker = "Coach Raj", text = "Show me you've got that fight in you!"},
    },
    success = {
        {speaker = "Coach Raj", text = "YES! That's what I'm talking about!"},
        {speaker = "Coach Raj", text = "See? When you focus on something you love, the pain fades."},
        {speaker = "Coach Raj", text = "Here -- I found this glowing piece near the court."},
        {speaker = "", text = "<3 You received a Heart Piece! (1/8)"},
        {speaker = "Coach Raj", text = "Keep going. Physical activity heals the soul."},
        {speaker = "Coach Raj", text = "Oh, and there's a girl named Lily near the center path."},
        {speaker = "Coach Raj", text = "She throws little festivals. Might cheer you up!"},
    },
    failure = {
        {speaker = "Coach Raj", text = "Hey, no worries! Even pros miss sometimes."},
        {speaker = "Coach Raj", text = "The point isn't winning -- it's not giving up."},
        {speaker = "Coach Raj", text = "Take a breath and try again whenever you're ready!"},
    },
}

Dialogues.npc_balloon = {
    intro = {
        {speaker = "Lily", text = "Oh hi there! Coach Raj sent you? You look like you could use some fun."},
        {speaker = "Lily", text = "I went through a bad breakup last year."},
        {speaker = "Lily", text = "I started throwing a little festival every weekend to cheer up."},
        {speaker = "Lily", text = "Balloons, confetti, music -- it reminded me joy still exists!"},
        {speaker = "Lily", text = "Help me pop these balloons! Get 15 in 25 seconds!"},
    },
    success = {
        {speaker = "Lily", text = "Haha! You're a natural! That was awesome!"},
        {speaker = "Lily", text = "See? There's still so much joy in the little things."},
        {speaker = "Lily", text = "Oh! Look what was inside this golden balloon!"},
        {speaker = "", text = "<3 You received a Heart Piece! (2/8)"},
        {speaker = "Lily", text = "Finding happiness in small moments -- that's the secret."},
        {speaker = "Lily", text = "You should talk to Arun over by the park. He's a runner."},
        {speaker = "Lily", text = "He taught me that healing starts with just... moving forward."},
    },
    failure = {
        {speaker = "Lily", text = "Aww, so close! But don't be sad about it!"},
        {speaker = "Lily", text = "The fun is in the trying, not just the winning!"},
        {speaker = "Lily", text = "Come back and try again -- I believe in you!"},
    },
}

Dialogues.npc_runner = {
    intro = {
        {speaker = "Arun", text = "Hey! Lily told me about you. Fellow wanderer, huh?"},
        {speaker = "Arun", text = "I run this path every morning."},
        {speaker = "Arun", text = "After my relationship ended, I felt stuck. Frozen."},
        {speaker = "Arun", text = "Running taught me that moving forward is a choice."},
        {speaker = "Arun", text = "Even when it hurts, you put one foot in front of the other."},
        {speaker = "Arun", text = "Race me to the end of the path! You have 20 seconds!"},
    },
    success = {
        {speaker = "Arun", text = "Whoa, you're fast! Or maybe I'm getting old, haha!"},
        {speaker = "Arun", text = "Running taught me: you can't outrun pain..."},
        {speaker = "Arun", text = "But you CAN run towards a better version of yourself."},
        {speaker = "", text = "<3 You received a Heart Piece! (3/8)"},
        {speaker = "Arun", text = "Keep moving forward, friend."},
        {speaker = "Arun", text = "There's someone near the crossing you need to meet."},
        {speaker = "Arun", text = "Meera -- she has a story about miscommunication. Listen carefully."},
    },
    failure = {
        {speaker = "Arun", text = "Almost had it! Don't worry, I didn't win my first race either."},
        {speaker = "Arun", text = "The finish line isn't going anywhere. Try again!"},
        {speaker = "Arun", text = "Remember: every step counts, even the slow ones."},
    },
}

Dialogues.npc_crossing = {
    intro = {
        {speaker = "Meera", text = "Hey... Arun sent you? He's a good friend."},
        {speaker = "Meera", text = "I had a terrible fight with my partner, Dev."},
        {speaker = "Meera", text = "It was all a miscommunication. We stopped listening."},
        {speaker = "Meera", text = "He's on the other side of the main road..."},
        {speaker = "Meera", text = "Could you take this flower to him? Tell him I'm sorry?"},
        {speaker = "Meera", text = "But watch out -- the traffic is crazy today!"},
        {speaker = "", text = "<3 Received: Red Rose -- deliver to Dev across the road!"},
    },
    success = {
        {speaker = "Dev", text = "She... she sent this? For me?"},
        {speaker = "Dev", text = "I was so stubborn. I should have listened."},
        {speaker = "Dev", text = "Thank you. You literally crossed traffic for love!"},
        {speaker = "Dev", text = "Here, this was stuck to the flower when I found it one day."},
        {speaker = "", text = "<3 You received a Heart Piece! (4/8)"},
        {speaker = "Dev", text = "Communication is everything. Don't forget that."},
        {speaker = "Dev", text = "There's an artist in the south village named Priya."},
        {speaker = "Dev", text = "She paints her feelings. You might connect with her."},
    },
    failure = {
        {speaker = "", text = "The traffic was too much! You had to turn back."},
        {speaker = "Meera", text = "Oh no! Are you okay? The traffic is brutal..."},
        {speaker = "Meera", text = "Please try again when you're ready. Dev needs to hear this."},
    },
}

Dialogues.npc_artist = {
    intro = {
        {speaker = "Priya", text = "Welcome to my little art corner! Dev told me about you."},
        {speaker = "Priya", text = "I paint what I feel. After my breakup, I painted my pain."},
        {speaker = "Priya", text = "And slowly, the colors of sadness turned into colors of hope."},
        {speaker = "Priya", text = "Art doesn't fix everything, but it gives pain a voice."},
        {speaker = "Priya", text = "I found this near my easel. I think it belongs to you."},
        {speaker = "", text = "<3 You received a Heart Piece! (5/8)"},
        {speaker = "Priya", text = "Have you met Uncle Mohan? He's in the park with his garden."},
        {speaker = "Priya", text = "The way he nurtures his plants... it's really beautiful."},
    },
}

Dialogues.npc_gardener = {
    intro = {
        {speaker = "Uncle Mohan", text = "Ah, young one. Priya told me you might come by."},
        {speaker = "Uncle Mohan", text = "Come, sit among the flowers."},
        {speaker = "Uncle Mohan", text = "I lost my wife five years ago. The grief was unbearable."},
        {speaker = "Uncle Mohan", text = "But I started this garden. Every plant is a memory."},
        {speaker = "Uncle Mohan", text = "Taking care of something kept me from falling apart."},
        {speaker = "Uncle Mohan", text = "This piece of something shiny was in the soil today."},
        {speaker = "", text = "<3 You received a Heart Piece! (6/8)"},
        {speaker = "Uncle Mohan", text = "Nurture yourself like you would a garden, child."},
        {speaker = "Uncle Mohan", text = "There's a young musician named Sam in the south-east."},
        {speaker = "Uncle Mohan", text = "His music has healing in it. You should hear him play."},
    },
}

Dialogues.npc_musician = {
    intro = {
        {speaker = "Sam", text = "~ ~ ... Oh, hey! Uncle Mohan said you'd find me."},
        {speaker = "Sam", text = "Music is how I heal. Every chord is a feeling."},
        {speaker = "Sam", text = "When words fail, music speaks."},
        {speaker = "Sam", text = "I wrote a song about letting go. Want to hear it?"},
        {speaker = "Sam", text = "...well, maybe next time. But here, take this."},
        {speaker = "", text = "<3 You received a Heart Piece! (7/8)"},
        {speaker = "Sam", text = "Find your melody, friend. It's in there somewhere."},
        {speaker = "Sam", text = "One more person you should visit: Dr. Asha."},
        {speaker = "Sam", text = "She's near the lake, south. She'll help you see the bigger picture."},
    },
}

Dialogues.npc_selfcare = {
    intro = {
        {speaker = "Dr. Asha", text = "I've been expecting you. Sam called ahead."},
        {speaker = "Dr. Asha", text = "I see you've been on quite a journey today."},
        {speaker = "Dr. Asha", text = "You've met people who healed through hobbies, the arts..."},
        {speaker = "Dr. Asha", text = "Physical activity, gardening, music, creativity..."},
        {speaker = "Dr. Asha", text = "Do you notice the common thread?"},
        {speaker = "Dr. Asha", text = "They all started by choosing to love themselves."},
        {speaker = "Dr. Asha", text = "The people didn't wait for someone to fix them."},
        {speaker = "Dr. Asha", text = "They invested in their health -- mental AND physical."},
        {speaker = "Dr. Asha", text = "That is the truest form of love."},
        {speaker = "Dr. Asha", text = "Here is the last piece. But you already knew, didn't you?"},
        {speaker = "", text = "<3 You received the FINAL Heart Piece! (8/8)"},
    },
}

Dialogues.ending = {
    {speaker = "", text = "As the last piece clicks into place..."},
    {speaker = "", text = "Your heart glows -- not back to what it was..."},
    {speaker = "", text = "...but into something STRONGER."},
    {speaker = "", text = "You learned that love isn't just about another person."},
    {speaker = "", text = "It's about basketball on a Tuesday evening."},
    {speaker = "", text = "It's about painting your feelings on a rainy day."},
    {speaker = "", text = "It's about growing a garden, running a race, writing a song."},
    {speaker = "", text = "It's about listening -- really listening -- to the people you love."},
    {speaker = "", text = "And most of all..."},
    {speaker = "", text = "It's about learning to love YOURSELF."},
    {speaker = "", text = "Your body. Your mind. Your journey."},
    {speaker = "", text = "Happy Valentine's Day. <3"},
    {speaker = "", text = "The heart you mended is yours. And it always was."},
}

return Dialogues
