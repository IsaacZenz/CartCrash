class_name Fortunes
## What Professor Probably has to say. None of it helps.

const ALL: Array[String] = [
	"A tall stranger will ask you for directions. Lie.",
	"You will soon meet a wall. Greet it with confidence.",
	"The road ahead is long, and most of it is on fire.",
	"Trust your instincts. No, not that one.",
	"Someone close to you is hiding a sandwich.",
	"Your lucky numbers are 4, 11 and the sound of a trombone.",
	"Great wealth awaits you. It has been waiting a while.",
	"Beware of the third Tuesday. The other Tuesdays are fine.",
	"He who hesitates misses the crash.",
	"Today is a good day to own fewer elbows.",
	"A friend will bring you good news and a bad fridge.",
	"The wheel that squeaks is trying to warn you.",
	"You have the heart of a lion. Please give it back.",
	"Patience is a virtue. Speed is a wheel on fire.",
	"Do not count your chickens. They find it rude.",
	"In a past life you were also late.",
	"The stars say yes. The mechanic says no.",
	"You will travel far, though not all in one piece.",
	"An old enemy returns. He wants his ladder back.",
	"What goes up must come down on your cart.",
	"Never lend a plunger to a man in a hurry.",
	"Your aura is purple. Have you tried washing it?",
	"The answer you seek is under the couch.",
	"Love is near. It is stuck in traffic.",
	"If at first you don't succeed, add another wheel.",
	"I see a seagull. The seagull sees you.",
	"Wisdom comes with age. Yours is running late.",
	"Someone will soon compliment your knees.",
	"The best things in life are bolted on badly.",
	"A closed door is just a wall with ambition.",
	"You will win an argument with a goose. Barely.",
	"Follow your dreams, except the one with the teeth.",
	"Honesty is the best policy. Helmets are second.",
	"Tomorrow will be like today, only damper.",
	"Your ancestors are watching. They brought snacks.",
	"Many hands make light work. Yours came off yesterday.",
	"You will find what you lost, right after you replace it.",
	"Never trust a man with a clean toolbox.",
	"The moon is in your house. It won't take its shoes off.",
	"Say yes to adventure. Say no to the soup.",
	"Your next idea will be brilliant. The one after that, less so.",
	"There is a spoon in your future. That is all I can see.",
	"Brakes are only a suggestion from the past.",
	"The pigeon knows what you did.",
	"You are one bolt away from greatness, or from the ditch.",
	"Soon you will understand everything. Then you will sneeze.",
	"Fortune favors the bold. Physics does not.",
	"A bath will solve more problems than you think.",
	"Keep your friends close and your Little Guy closer.",
	"I was going to say something wise, but the rabbit ate my notes.",
	"Good things come to those who steer.",
	"You will be remembered. Mostly by the insurance company.",
	"Do not look behind you. It's nothing, but don't.",
	"Every ending is a beginning, and every hill has a bottom.",
	"The next person you meet has excellent gravel.",
	"Speak softly and carry a big fish.",
	"Your luck will change at the next bump.",
	"There is no shame in hugging a mattress.",
	"A wise man once told me nothing. He was busy.",
	"Results may vary. They usually do.",
]

## The ones that haven't been told yet, so you don't hear the same twice in a row.
static var _left: Array[String] = []


static func tell(rng: RandomNumberGenerator) -> String:
	if _left.is_empty():
		_left = ALL.duplicate()
	return _left.pop_at(rng.randi() % _left.size())
