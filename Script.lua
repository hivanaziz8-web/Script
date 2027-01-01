--!nonstrict
-- ============================================================================
-- GrammarFixer v11 — Roblox grammar + punctuation + smart autocorrect
-- Loadstring-ready. No external deps. Mobile-friendly.
-- Hooks new TextChatService chat UI (CoreGui + PlayerGui).
-- Includes: phrase fixes, typo table, big dictionary, names, slang keep,
-- suffix wordlist, toggle (button + keybind + chat command), debug exports.
-- ============================================================================

local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ============================================================================
-- RULE TABLES
-- ============================================================================

local CONTRACTIONS = {
	{"i am", "I'm"}, {"i have", "I've"}, {"i will", "I'll"},
	{"i would", "I'd"}, {"you are", "you're"}, {"you have", "you've"},
	{"you will", "you'll"}, {"you would", "you'd"}, {"they are", "they're"},
	{"they have", "they've"}, {"they will", "they'll"}, {"they would", "they'd"},
	{"we are", "we're"}, {"we have", "we've"}, {"we will", "we'll"},
	{"we would", "we'd"}, {"it is", "it's"}, {"it has", "it's"},
	{"that is", "that's"}, {"that has", "that's"}, {"there is", "there's"},
	{"there are", "there're"}, {"what is", "what's"}, {"what are", "what're"},
	{"who is", "who's"}, {"who are", "who're"}, {"where is", "where's"},
	{"when is", "when's"}, {"why is", "why's"}, {"how is", "how's"},
	{"do not", "don't"}, {"does not", "doesn't"}, {"did not", "didn't"},
	{"can not", "can't"}, {"cannot", "can't"}, {"could not", "couldn't"},
	{"should not", "shouldn't"}, {"would not", "wouldn't"},
	{"will not", "won't"}, {"is not", "isn't"}, {"are not", "aren't"},
	{"was not", "wasn't"}, {"were not", "weren't"}, {"have not", "haven't"},
	{"has not", "hasn't"}, {"had not", "hadn't"}, {"might not", "mightn't"},
	{"must not", "mustn't"}, {"shall not", "shan't"},
	{"dont", "don't"}, {"cant", "can't"}, {"wont", "won't"},
	{"didnt", "didn't"}, {"doesnt", "doesn't"}, {"isnt", "isn't"},
	{"wasnt", "wasn't"}, {"werent", "weren't"}, {"arent", "aren't"},
	{"couldnt", "couldn't"}, {"shouldnt", "shouldn't"}, {"wouldnt", "wouldn't"},
	{"havent", "haven't"}, {"hasnt", "hasn't"}, {"hadnt", "hadn't"},
	{"ive", "I've"}, {"ill", "I'll"}, {"im", "I'm"}, {"id", "I'd"},
	{"youre", "you're"}, {"theyre", "they're"}, {"weve", "we've"},
	{"theyve", "they've"}, {"youve", "you've"}, {"wouldve", "would've"},
	{"couldve", "could've"}, {"shouldve", "should've"},
	{"its", "it's"}, {"thats", "that's"}, {"theres", "there's"},
	{"whats", "what's"}, {"whos", "who's"}, {"wheres", "where's"},
	{"whens", "when's"}, {"whys", "why's"}, {"hows", "how's"},
}

local WORDS = {
	["u"] = "you", ["ur"] = "your", ["r"] = "are", ["y"] = "why",
	["pls"] = "please", ["plz"] = "please", ["thx"] = "thanks",
	["ty"] = "thank you", ["np"] = "no problem", ["nvm"] = "never mind",
	["idk"] = "I don't know", ["imo"] = "in my opinion",
	["imho"] = "in my humble opinion", ["idc"] = "I don't care",
	["tbh"] = "to be honest", ["ik"] = "I know", ["ikr"] = "I know, right",
	["rn"] = "right now", ["ngl"] = "not gonna lie",
	["fr"] = "for real", ["frfr"] = "for real, for real",
	["ppl"] = "people", ["bc"] = "because", ["cus"] = "because",
	["cuz"] = "because", ["gonna"] = "going to", ["wanna"] = "want to",
	["gotta"] = "got to", ["kinda"] = "kind of", ["sorta"] = "sort of",
	["alot"] = "a lot", ["def"] = "definitely", ["definately"] = "definitely",
	["recieve"] = "receive", ["seperate"] = "separate",
	["teh"] = "the", ["hte"] = "the", ["adn"] = "and", ["nad"] = "and",
	["taht"] = "that", ["thier"] = "their", ["becuase"] = "because",
	["beacuse"] = "because", ["becasue"] = "because", ["freind"] = "friend",
	["wich"] = "which", ["wihch"] = "which", ["beleive"] = "believe",
	["belive"] = "believe", ["acheive"] = "achieve", ["accross"] = "across",
	["untill"] = "until", ["tommorow"] = "tomorrow", ["tommorrow"] = "tomorrow",
	["truely"] = "truly", ["arguement"] = "argument",
	["enviroment"] = "environment", ["goverment"] = "government",
	["neccessary"] = "necessary", ["occured"] = "occurred",
	["occassion"] = "occasion", ["publically"] = "publicly",
	["realy"] = "really", ["writting"] = "writing", ["begining"] = "beginning",
	["comming"] = "coming", ["runing"] = "running", ["stoping"] = "stopping",
	["swiming"] = "swimming", ["geting"] = "getting", ["puting"] = "putting",
	["gg"] = "good game", ["ez"] = "easy", ["wp"] = "well played",
	["glhf"] = "good luck, have fun", ["afk"] = "away from keyboard",
	["brb"] = "be right back", ["omw"] = "on my way",
	["smh"] = "shaking my head", ["fyi"] = "for your information",
	["btw"] = "by the way", ["asap"] = "as soon as possible",
	["fomo"] = "fear of missing out", ["irl"] = "in real life",
	["dm"] = "direct message", ["lmao"] = "laughing my ass off",
	["rofl"] = "rolling on the floor laughing", ["wtf"] = "what the heck",
	["omg"] = "oh my god", ["tho"] = "though", ["thru"] = "through",
	["ya"] = "you", ["yall"] = "you all", ["hafta"] = "have to",
	["oughta"] = "ought to", ["lemme"] = "let me", ["gimme"] = "give me",
	["dunno"] = "don't know", ["outta"] = "out of", ["lotta"] = "lot of",
}

-- ============================================================================
-- COMMON TYPOS — direct substitution (no distance search)
-- ============================================================================

local TYPO_FIX = {
	["teh"] = "the", ["hte"] = "the", ["th"] = "the",
	["adn"] = "and", ["anbd"] = "and", ["nad"] = "and",
	["taht"] = "that", ["thta"] = "that",
	["thier"] = "their", ["thie"] = "their",
	["becuase"] = "because", ["beacuse"] = "because", ["becasue"] = "because",
	["becuse"] = "because", ["bcause"] = "because",
	["freind"] = "friend", ["firend"] = "friend",
	["wich"] = "which", ["wihch"] = "which", ["whcih"] = "which",
	["beleive"] = "believe", ["belive"] = "believe", ["beleve"] = "believe",
	["acheive"] = "achieve", ["acheve"] = "achieve",
	["accross"] = "across", ["acros"] = "across",
	["untill"] = "until", ["untl"] = "until",
	["tommorow"] = "tomorrow", ["tommorrow"] = "tomorrow", ["tomorow"] = "tomorrow",
	["truely"] = "truly", ["arguement"] = "argument",
	["enviroment"] = "environment", ["goverment"] = "government",
	["neccessary"] = "necessary", ["necesary"] = "necessary",
	["occured"] = "occurred", ["occassion"] = "occasion",
	["publically"] = "publicly", ["realy"] = "really",
	["writting"] = "writing", ["begining"] = "beginning",
	["comming"] = "coming", ["runing"] = "running", ["stoping"] = "stopping",
	["swiming"] = "swimming", ["geting"] = "getting", ["puting"] = "putting",
	["definately"] = "definitely", ["definitly"] = "definitely",
	["recieve"] = "receive", ["seperate"] = "separate",
	["maintainance"] = "maintenance", ["maintanence"] = "maintenance",
	["occurance"] = "occurrence", ["occurence"] = "occurrence",
	["independant"] = "independent", ["indipendent"] = "independent",
	["responsable"] = "responsible", ["responsibile"] = "responsible",
	["succesful"] = "successful", ["sucessful"] = "successful",
	["knowlege"] = "knowledge", ["knowledgable"] = "knowledgeable",
	["acheivment"] = "achievement", ["achievment"] = "achievement",
	["availible"] = "available", ["avaliable"] = "available",
	["embarass"] = "embarrass", ["embarassing"] = "embarrassing",
	["harrass"] = "harass", ["harrassment"] = "harassment",
	["priviledge"] = "privilege", ["privilige"] = "privilege",
	["rythm"] = "rhythm", ["rythem"] = "rhythm",
	["calender"] = "calendar", ["cemetary"] = "cemetery",
	["consciense"] = "conscience", ["concience"] = "conscience",
	["consciencious"] = "conscientious",
	["existance"] = "existence", ["foriegn"] = "foreign", ["forign"] = "foreign",
	["gaurantee"] = "guarantee", ["garantee"] = "guarantee", ["guarentee"] = "guarantee",
	["hierachy"] = "hierarchy", ["humourous"] = "humorous",
	["immediatly"] = "immediately", ["immediatley"] = "immediately",
	["indispensible"] = "indispensable",
	["inteligent"] = "intelligent", ["inteligence"] = "intelligence",
	["interupt"] = "interrupt", ["interupted"] = "interrupted",
	["irresistable"] = "irresistible", ["judgement"] = "judgment",
	["liason"] = "liaison", ["lightening"] = "lightning",
	["managment"] = "management",
	["mispell"] = "misspell", ["mispelled"] = "misspelled",
	["mispelling"] = "misspelling", ["mispellings"] = "misspellings",
	["misspel"] = "misspell", ["misspelt"] = "misspelled",
	["noticable"] = "noticeable", ["occassionally"] = "occasionally",
	["ommision"] = "omission", ["ommission"] = "omission",
	["oppurtunity"] = "opportunity", ["opprotunity"] = "opportunity",
	["paralell"] = "parallel", ["paralel"] = "parallel",
	["passtime"] = "pastime", ["pasttime"] = "pastime",
	["peculier"] = "peculiar", ["persistant"] = "persistent",
	["personel"] = "personnel", ["personell"] = "personnel",
	["posession"] = "possession", ["prefered"] = "preferred",
	["prefering"] = "preferring", ["pronounciation"] = "pronunciation",
	["publicaly"] = "publicly", ["questionaire"] = "questionnaire",
	["recomend"] = "recommend", ["recomendation"] = "recommendation",
	["refered"] = "referred", ["refering"] = "referring",
	["relevent"] = "relevant", ["religous"] = "religious",
	["remeber"] = "remember", ["remebered"] = "remembered",
	["repitition"] = "repetition", ["resistence"] = "resistance",
	["restaraunt"] = "restaurant", ["resturant"] = "restaurant",
	["sacreligious"] = "sacrilegious",
	["sargent"] = "sergeant", ["sergent"] = "sergeant",
	["seige"] = "siege", ["sieze"] = "seize", ["siezed"] = "seized",
	["similiar"] = "similar", ["sincerly"] = "sincerely", ["sincerley"] = "sincerely",
	["speach"] = "speech", ["sucess"] = "success", ["sucessful"] = "successful",
	["supercede"] = "supersede", ["suprise"] = "surprise",
	["suprised"] = "surprised", ["suprising"] = "surprising",
	["tatoo"] = "tattoo", ["tatoos"] = "tattoos",
	["tendancy"] = "tendency", ["therefor"] = "therefore", ["therfore"] = "therefore",
	["threshhold"] = "threshold", ["tounge"] = "tongue", ["truley"] = "truly",
	["unforseen"] = "unforeseen", ["unfortunatly"] = "unfortunately",
	["unfortunatley"] = "unfortunately", ["unneccessary"] = "unnecessary",
	["unecessary"] = "unnecessary", ["usefull"] = "useful", ["usfull"] = "useful",
	["vaccuum"] = "vacuum", ["vehical"] = "vehicle",
	["vengance"] = "vengeance", ["vengence"] = "vengeance",
	["vetween"] = "between", ["wether"] = "whether", ["whereever"] = "wherever",
	["wierd"] = "weird", ["writeing"] = "writing", ["yatch"] = "yacht",
	-- fast-typing transpositions
	["thr"] = "the", ["waht"] = "what", ["whta"] = "what", ["whast"] = "what",
	["wiht"] = "with", ["wtih"] = "with", ["wth"] = "with",
	["fomr"] = "from", ["forr"] = "for", ["fro"] = "for",
	["yuo"] = "you", ["oyu"] = "you",
	["thsi"] = "this", ["tihs"] = "this", ["ths"] = "this",
	["jsut"] = "just", ["jstu"] = "just", ["juts"] = "just",
	["knwo"] = "know", ["konw"] = "know",
	["thikn"] = "think", ["tihnk"] = "think",
	["lsit"] = "list", ["lsiten"] = "listen", ["lsitne"] = "listen",
	["frend"] = "friend", ["wokr"] = "work", ["wrok"] = "work",
	["wokring"] = "working", ["timr"] = "time", ["tiem"] = "time", ["tme"] = "time",
	["yera"] = "year", ["yaer"] = "year",
	["peopel"] = "people", ["poeple"] = "people", ["pepole"] = "people",
	-- joined words
	["alittle"] = "a little", ["atleast"] = "at least", ["atmost"] = "at most",
	["infront"] = "in front", ["incase"] = "in case", ["infact"] = "in fact",
	["aswell"] = "as well", ["aslong"] = "as long", ["asfar"] = "as far",
	["asmuch"] = "as much", ["ofcourse"] = "of course", ["offcourse"] = "of course",
	["everyday"] = "every day", ["everytime"] = "every time",
	["anytime"] = "any time", ["nevermind"] = "never mind",
	["nomatter"] = "no matter", ["noproblem"] = "no problem",
	["nobigdeal"] = "no big deal",
	-- dropped-letter -ing
	["somethin"] = "something", ["nothin"] = "nothing",
	["anythin"] = "anything", ["everythin"] = "everything",
	["talkin"] = "talking", ["walkin"] = "walking", ["lookin"] = "looking",
	["comin"] = "coming", ["goin"] = "going", ["doin"] = "doing",
	["sayin"] = "saying", ["tryin"] = "trying", ["gettin"] = "getting",
	["puttin"] = "putting", ["runnin"] = "running", ["swimmin"] = "swimming",
	["playin"] = "playing", ["workin"] = "working", ["thinkin"] = "thinking",
	["feelin"] = "feeling", ["wantin"] = "wanting", ["needin"] = "needing",
	["havin"] = "having", ["bein"] = "being", ["lovin"] = "loving",
	["hatin"] = "hating", ["cryin"] = "crying", ["smilin"] = "smiling",
	["laughin"] = "laughing", ["dancin"] = "dancing", ["singin"] = "singing",
	["jumpin"] = "jumping", ["chillin"] = "chilling", ["vibin"] = "vibing",
	["freakin"] = "freaking", ["screamin"] = "screaming",
	["kickin"] = "kicking", ["hittin"] = "hitting", ["sittin"] = "sitting",
	["lyin"] = "lying", ["spinnin"] = "spinning", ["winnin"] = "winning",
	["losin"] = "losing", ["usin"] = "using", ["makin"] = "making",
	["takin"] = "taking", ["givin"] = "giving", ["keepin"] = "keeping",
	["holdin"] = "holding", ["tellin"] = "telling", ["showin"] = "showing",
	["knowin"] = "knowing", ["hopin"] = "hoping", ["wishin"] = "wishing",
	["waitin"] = "waiting", ["watchin"] = "watching", ["listenin"] = "listening",
	["studin"] = "studying", ["teachin"] = "teaching", ["learnin"] = "learning",
	["readin"] = "reading", ["writin"] = "writing", ["drawin"] = "drawing",
	["paintin"] = "painting", ["cookin"] = "cooking", ["cleanin"] = "cleaning",
	["drivin"] = "driving", ["ridin"] = "riding", ["flyin"] = "flying",
	["swimin"] = "swimming", ["climbin"] = "climbing", ["fallin"] = "falling",
	["risin"] = "rising", ["standin"] = "standing", ["layin"] = "laying",
	["hangin"] = "hanging", ["openin"] = "opening", ["closin"] = "closing",
	["turnin"] = "turning", ["movin"] = "moving", ["changin"] = "changing",
	["fixin"] = "fixing", ["buildin"] = "building", ["breakin"] = "breaking",
	["spendin"] = "spending", ["buyin"] = "buying", ["sellin"] = "selling",
	["payin"] = "paying", ["countin"] = "counting", ["checkin"] = "checking",
	["packin"] = "packing", ["prayin"] = "praying", ["shoppin"] = "shopping",
	["travelin"] = "traveling", ["explorin"] = "exploring",
	["discoverin"] = "discovering", ["findin"] = "finding",
	["searchin"] = "searching", ["askin"] = "asking",
	["answerin"] = "answering", ["questionin"] = "questioning",
	["wonderin"] = "wondering", ["guessin"] = "guessing",
	-- Common fast-typing and mobile keyboard mistakes.
	["becaus"] = "because", ["becausse"] = "because", ["becuasee"] = "because",
	["thsi"] = "this", ["tihs"] = "this", ["tjis"] = "this", ["ths"] = "this",
	["jsut"] = "just", ["juts"] = "just", ["jus"] = "just",
	["waht"] = "what", ["whta"] = "what", ["wath"] = "what",
	["whre"] = "where", ["wehre"] = "where", ["werhe"] = "where",
	["woudl"] = "would", ["wolud"] = "would", ["woud"] = "would",
	["coudl"] = "could", ["colud"] = "could", ["shoudl"] = "should", ["sholud"] = "should",
	["dont"] = "don't", ["doesnt"] = "doesn't", ["didnt"] = "didn't",
	["cant"] = "can't", ["wont"] = "won't", ["isnt"] = "isn't", ["arent"] = "aren't",
	["youre"] = "you're", ["theyre"] = "they're", ["weree"] = "we're",
	["thats"] = "that's", ["whats"] = "what's", ["hows"] = "how's",
	["becuase"] = "because", ["definately"] = "definitely", ["seperately"] = "separately",
	["probly"] = "probably", ["prolly"] = "probably", ["peaple"] = "people", ["poeple"] = "people",
	["freind"] = "friend", ["frend"] = "friend", ["thier"] = "their", ["theree"] = "there",
	["alot"] = "a lot", ["everytime"] = "every time", ["alrighty"] = "alright",
	["reccomend"] = "recommend", ["recomend"] = "recommend", ["realy"] = "really",
	["tommorow"] = "tomorrow", ["tomorow"] = "tomorrow", ["yesturday"] = "yesterday",
	["becuase"] = "because", ["thnaks"] = "thanks", ["tahnks"] = "thanks",
	["goood"] = "good", ["godo"] = "good", ["gud"] = "good",
	["awsome"] = "awesome", ["amzing"] = "amazing", ["definetly"] = "definitely",
}

-- Merge typos into WORDS so the existing word-map pass applies them.
for k, v in pairs(TYPO_FIX) do WORDS[k] = v end

-- ============================================================================
-- PROPER NOUNS / QUESTION / EXCLAIM / COMMA TABLES
-- ============================================================================

local PROPER = {
	"roblox", "luau", "lua", "discord", "windows", "linux", "macos",
	"android", "ios", "google", "microsoft", "apple", "amazon",
	"minecraft", "fortnite", "steam", "epic", "github", "gitlab",
	"javascript", "typescript", "python", "rust", "golang", "java",
	"html", "css", "json", "xml", "yaml", "sql",
}

local QUESTION_STARTERS = {
	"what", "who", "where", "when", "why", "how", "which",
	"is", "are", "was", "were", "do", "does", "did",
	"can", "could", "should", "would", "will", "may", "might", "must",
	"have", "has", "had", "am", "isn't", "aren't", "don't",
	"doesn't", "didn't", "can't", "couldn't", "shouldn't", "wouldn't", "won't",
}

local EXCLAIM_WORDS = {
	"wow", "omg", "hey", "yo", "stop", "no", "yes", "yay", "woah",
	"whoa", "amazing", "awesome", "great", "cool", "nice", "damn",
	"heck", "fuck", "shit", "holy", "god", "omfg", "gg", "wp",
	"woo", "woohoo", "wee", "yess", "noo", "yippee", "yipee",
}

local COMMA_CONJUNCTIONS = { "but", "because", "although", "though", "however", "so", "yet" }

-- ============================================================================
-- SLANG KEEP — laughs and cheers only
-- ============================================================================

local SLANG_KEEP = {
	"haha","hahaha","hahahaha","hahahahaha",
	"hah","hahh","hahhh",
	"hehe","hehehe","hehehehe",
	"hihi","hihihi",
	"lol","lolol","lololol","lolololol",
	"lmao","lmaoo","lmaooo","lmaoooo",
	"lmfao","lmfaoo","lmfaooo",
	"rofl","roflmao",
	"xd","xdd","xddd",
	"lul","lulw","lulul",
	"woo","wooo","woooo","wooooo",
	"woohoo","woohooo","woohoooo",
	"wee","weee","weeee",
	"yay","yayy","yayyy","yayyyy",
	"yess","yesss","yessss",
	"noo","nooo","noooo",
	"aha","ahaha","ahahaha",
	"yippee","yipee",
}

-- ============================================================================
-- PHRASE FIXES — fast-typed word pairs
-- ============================================================================

local PHRASE_FIXES = {
	["how ar eu"] = "how are you",
	["how r eu"] = "how are you",
	["what ar eu"] = "what are you",
	["where ar eu"] = "where are you",
	["who ar eu"] = "who are you",
	["why ar eu"] = "why are you",
	["ar eu"] = "are you",
	["ar u"] = "are you",
	["ar yu"] = "are you",
	["ar yuo"] = "are you",
	["r u"] = "are you",
	["r yu"] = "are you",
	["r yuo"] = "are you",
	["are u"] = "are you",
	["are yu"] = "are you",
	["how ar"] = "how are",
	["how r"] = "how are",
	["how yu"] = "how you",
	["what ar"] = "what are",
	["what r"] = "what are",
	["what yu"] = "what you",
	["where ar"] = "where are",
	["where r"] = "where are",
	["who ar"] = "who are",
	["who r"] = "who are",
	["why ar"] = "why are",
	["why r"] = "why are",
	["when ar"] = "when are",
	["when r"] = "when are",
	["can u"] = "can you", ["can yu"] = "can you",
	["do u"] = "do you", ["do yu"] = "do you",
	["did u"] = "did you", ["did yu"] = "did you",
	["will u"] = "will you", ["will yu"] = "will you",
	["would u"] = "would you", ["could u"] = "could you", ["should u"] = "should you",
	["hav u"] = "have you", ["have u"] = "have you",
	["got u"] = "got you",
	["thank u"] = "thank you", ["thx u"] = "thank you", ["thx yu"] = "thank you",
	["i luv u"] = "I love you", ["i love u"] = "I love you",
	["luv u"] = "love you", ["luv yu"] = "love you",
	["i m"] = "I'm",
	["im going"] = "I'm going", ["im gonna"] = "I'm going to",
	["im finna"] = "I'm going to", ["im tryna"] = "I'm trying to",
	["im bouta"] = "I'm about to", ["im abouta"] = "I'm about to",
	["im not"] = "I'm not", ["im so"] = "I'm so", ["im just"] = "I'm just",
	["im here"] = "I'm here", ["im there"] = "I'm there", ["im back"] = "I'm back",
	["im done"] = "I'm done", ["im good"] = "I'm good", ["im fine"] = "I'm fine",
	["im ok"] = "I'm okay", ["im okay"] = "I'm okay",
	["idk why"] = "I don't know why", ["idk what"] = "I don't know what",
	["idk how"] = "I don't know how", ["idk where"] = "I don't know where",
	["idk when"] = "I don't know when", ["idk who"] = "I don't know who",
	["idk if"] = "I don't know if",
	["idk man"] = "I don't know, man", ["idk bro"] = "I don't know, bro",
	["idk bruh"] = "I don't know, bruh", ["idk lol"] = "I don't know, lol",
	["idk tbh"] = "I don't know, to be honest",
	["i think"] = "I think", ["i feel"] = "I feel", ["i want"] = "I want",
	["i need"] = "I need", ["i know"] = "I know",
	["i dont"] = "I don't", ["i cant"] = "I can't", ["i wont"] = "I won't",
	["i will"] = "I will", ["i would"] = "I would", ["i could"] = "I could",
	["i should"] = "I should", ["i might"] = "I might", ["i must"] = "I must",
	["i was"] = "I was", ["i have"] = "I have", ["i had"] = "I had",
	["i do"] = "I do", ["i did"] = "I did", ["i see"] = "I see",
	["i saw"] = "I saw", ["i said"] = "I said", ["i say"] = "I say",
	["i go"] = "I go", ["i went"] = "I went",
	["i come"] = "I come", ["i came"] = "I came",
	["i take"] = "I take", ["i took"] = "I took",
	["i give"] = "I give", ["i gave"] = "I gave",
	["i make"] = "I make", ["i made"] = "I made",
	["i get"] = "I get", ["i got"] = "I got", ["i put"] = "I put",
	["i keep"] = "I keep", ["i kept"] = "I kept", ["i let"] = "I let",
	["i felt"] = "I felt", ["i find"] = "I find", ["i found"] = "I found",
	["i tell"] = "I tell", ["i told"] = "I told",
	["i ask"] = "I ask", ["i asked"] = "I asked",
	["i try"] = "I try", ["i tried"] = "I tried",
	["i call"] = "I call", ["i called"] = "I called",
	["i want to"] = "I want to", ["i wanna"] = "I want to",
	["i need to"] = "I need to", ["i gotta"] = "I have to",
	["i have to"] = "I have to",
	["i going to"] = "I'm going to", ["i gonna"] = "I'm going to",
	["i finna"] = "I'm going to", ["i tryna"] = "I'm trying to",
	["i bouta"] = "I'm about to", ["i abouta"] = "I'm about to",
	["im goin"] = "I'm going", ["im comin"] = "I'm coming",
	["im gettin"] = "I'm getting", ["im doin"] = "I'm doing",
	["im sayin"] = "I'm saying", ["im thinkin"] = "I'm thinking",
	["im lookin"] = "I'm looking", ["im feelin"] = "I'm feeling",
	["im goin to"] = "I'm going to", ["im goin 2"] = "I'm going to",
	["goin to"] = "going to", ["goin 2"] = "going to",
	["comin to"] = "coming to", ["doin it"] = "doing it", ["sayin it"] = "saying it",
	["tryna go"] = "trying to go", ["tryna do"] = "trying to do",
	["tryna be"] = "trying to be", ["tryna get"] = "trying to get",
	["gonna go"] = "going to go", ["gonna do"] = "going to do",
	["gonna be"] = "going to be", ["gonna get"] = "going to get",
	["wanna go"] = "want to go", ["wanna do"] = "want to do",
	["wanna be"] = "want to be", ["wanna get"] = "want to get",
	["gotta go"] = "got to go", ["gotta do"] = "got to do",
	["gotta be"] = "got to be", ["gotta get"] = "got to get",
	["i cant wait"] = "I can't wait", ["cant wait"] = "can't wait",
	["cant believe"] = "can't believe", ["cant do"] = "can't do",
	["cant go"] = "can't go", ["cant be"] = "can't be", ["cant get"] = "can't get",
	["dont know"] = "don't know", ["dont care"] = "don't care",
	["dont want"] = "don't want", ["dont need"] = "don't need",
	["dont like"] = "don't like", ["dont have"] = "don't have",
	["dont do"] = "don't do", ["dont go"] = "don't go",
	["dont be"] = "don't be", ["dont get"] = "don't get",
	["wont be"] = "won't be", ["wont go"] = "won't go",
	["wont do"] = "won't do", ["wont get"] = "won't get",
	["didnt know"] = "didn't know", ["didnt do"] = "didn't do",
	["didnt go"] = "didn't go", ["didnt see"] = "didn't see",
	["didnt say"] = "didn't say", ["didnt think"] = "didn't think",
	["didnt want"] = "didn't want", ["didnt need"] = "didn't need",
	["didnt like"] = "didn't like",
	["doesnt work"] = "doesn't work", ["doesnt matter"] = "doesn't matter",
	["doesnt make"] = "doesn't make", ["doesnt have"] = "doesn't have",
	["isnt that"] = "isn't that", ["isnt it"] = "isn't it",
	["isnt this"] = "isn't this", ["isnt good"] = "isn't good",
	["isnt bad"] = "isn't bad",
	["wasnt me"] = "wasn't me", ["wasnt there"] = "wasn't there",
	["wasnt here"] = "wasn't here",
	["arent you"] = "aren't you", ["arent we"] = "aren't we",
	["arent they"] = "aren't they", ["arent these"] = "aren't these",
	["couldnt do"] = "couldn't do", ["couldnt be"] = "couldn't be",
	["couldnt get"] = "couldn't get", ["couldnt find"] = "couldn't find",
	["couldnt see"] = "couldn't see",
	["shouldnt be"] = "shouldn't be", ["shouldnt do"] = "shouldn't do",
	["shouldnt go"] = "shouldn't go",
	["wouldnt be"] = "wouldn't be", ["wouldnt do"] = "wouldn't do",
	["wouldnt go"] = "wouldn't go",
	["havent seen"] = "haven't seen", ["havent been"] = "haven't been",
	["havent done"] = "haven't done", ["havent got"] = "haven't got",
	["hasnt been"] = "hasn't been", ["hasnt done"] = "hasn't done",
	["hasnt seen"] = "hasn't seen",
	["thats why"] = "that's why", ["thats what"] = "that's what",
	["thats how"] = "that's how", ["thats when"] = "that's when",
	["thats where"] = "that's where", ["thats who"] = "that's who",
	["thats it"] = "that's it", ["thats good"] = "that's good",
	["thats bad"] = "that's bad", ["thats cool"] = "that's cool",
	["thats nice"] = "that's nice", ["thats funny"] = "that's funny",
	["thats crazy"] = "that's crazy", ["thats wild"] = "that's wild",
	["thats right"] = "that's right", ["thats wrong"] = "that's wrong",
	["thats true"] = "that's true", ["thats false"] = "that's false",
	["thats great"] = "that's great", ["thats awesome"] = "that's awesome",
	["thats amazing"] = "that's amazing", ["thats terrible"] = "that's terrible",
	["thats awful"] = "that's awful",
	["whats up"] = "what's up", ["whats good"] = "what's good",
	["whats new"] = "what's new", ["whats happening"] = "what's happening",
	["whats going on"] = "what's going on", ["whats wrong"] = "what's wrong",
	["whats right"] = "what's right", ["whats that"] = "what's that",
	["whats this"] = "what's this", ["whats it"] = "what's it",
	["whats the"] = "what's the", ["whats your"] = "what's your",
	["whats my"] = "what's my", ["whats his"] = "what's his",
	["whats her"] = "what's her", ["whats our"] = "what's our",
	["whats their"] = "what's their",
	["wheres the"] = "where's the", ["wheres my"] = "where's my",
	["wheres your"] = "where's your", ["wheres he"] = "where's he",
	["wheres she"] = "where's she", ["wheres it"] = "where's it",
	["wheres that"] = "where's that", ["wheres this"] = "where's this",
	["whos there"] = "who's there", ["whos here"] = "who's here",
	["whos that"] = "who's that", ["whos this"] = "who's this",
	["whos it"] = "who's it", ["whos he"] = "who's he",
	["whos she"] = "who's she", ["whos your"] = "who's your",
	["theres a"] = "there's a", ["theres no"] = "there's no",
	["theres some"] = "there's some", ["theres one"] = "there's one",
	["theres two"] = "there's two", ["theres three"] = "there's three",
	["theres nothing"] = "there's nothing", ["theres something"] = "there's something",
	["theres someone"] = "there's someone",
	["lets go"] = "let's go", ["lets do"] = "let's do", ["lets be"] = "let's be",
	["lets get"] = "let's get", ["lets see"] = "let's see", ["lets try"] = "let's try",
	["lets play"] = "let's play", ["lets talk"] = "let's talk", ["lets eat"] = "let's eat",
	["lets start"] = "let's start", ["lets stop"] = "let's stop",
	["lets wait"] = "let's wait", ["lets check"] = "let's check",
	["lets go out"] = "let's go out",
	["how r u"] = "how are you", ["how r yu"] = "how are you",
	["how r u doing"] = "how are you doing", ["how u doing"] = "how are you doing",
	["how yu doing"] = "how are you doing",
	["what r u"] = "what are you", ["what r yu"] = "what are you",
	["what r u doing"] = "what are you doing",
	["where r u"] = "where are you", ["where r yu"] = "where are you",
	["who r u"] = "who are you", ["who r yu"] = "who are you",
	["why r u"] = "why are you", ["why r yu"] = "why are you",
	["when r u"] = "when are you", ["when r yu"] = "when are you",
	["r u ok"] = "are you okay", ["r u okay"] = "are you okay",
	["r u good"] = "are you good", ["r u fine"] = "are you fine",
	["r u sure"] = "are you sure", ["r u serious"] = "are you serious",
	["r u ready"] = "are you ready", ["r u there"] = "are you there",
	["r u here"] = "are you here", ["r u coming"] = "are you coming",
	["r u going"] = "are you going", ["r u free"] = "are you free",
	["r u busy"] = "are you busy", ["r u done"] = "are you done",
	["u r"] = "you are", ["u r a"] = "you are a", ["u r so"] = "you are so",
	["u r the"] = "you are the", ["u r my"] = "you are my",
	["u r not"] = "you are not", ["u r cool"] = "you are cool",
	["u r nice"] = "you are nice", ["u r good"] = "you are good",
	["u r bad"] = "you are bad", ["u r right"] = "you are right",
	["u r wrong"] = "you are wrong", ["u r dumb"] = "you are dumb",
	["u r smart"] = "you are smart", ["u r funny"] = "you are funny",
	["u r weird"] = "you are weird", ["u r crazy"] = "you are crazy",
	["u r awesome"] = "you are awesome", ["u r amazing"] = "you are amazing",
	["u r the best"] = "you are the best",
	["ur a"] = "you're a", ["ur so"] = "you're so", ["ur the"] = "you're the",
	["ur my"] = "you're my", ["ur not"] = "you're not", ["ur cool"] = "you're cool",
	["ur nice"] = "you're nice", ["ur good"] = "you're good",
	["ur bad"] = "you're bad", ["ur right"] = "you're right",
	["ur wrong"] = "you're wrong", ["ur dumb"] = "you're dumb",
	["ur smart"] = "you're smart", ["ur funny"] = "you're funny",
	["ur weird"] = "you're weird", ["ur crazy"] = "you're crazy",
	["ur awesome"] = "you're awesome", ["ur amazing"] = "you're amazing",
	["ur the best"] = "you're the best", ["ur welcome"] = "you're welcome",
	["ur lying"] = "you're lying", ["ur joking"] = "you're joking",
	["ur kidding"] = "you're kidding", ["ur insane"] = "you're insane",
	["ur stupid"] = "you're stupid", ["ur the worst"] = "you're the worst",
	["ur beautiful"] = "you're beautiful", ["ur handsome"] = "you're handsome",
	["ur cute"] = "you're cute", ["ur pretty"] = "you're pretty",
	["ur gorgeous"] = "you're gorgeous", ["ur incredible"] = "you're incredible",
	["ur wonderful"] = "you're wonderful", ["ur fantastic"] = "you're fantastic",
	["ur perfect"] = "you're perfect",
}

-- ============================================================================
-- NAMES (protected from autocorrect)
-- ============================================================================

local NAMES = {
	"james","john","robert","michael","william","david","richard","joseph","thomas","charles",
	"christopher","daniel","matthew","anthony","donald","mark","paul","steven","andrew","kenneth",
	"joshua","kevin","brian","george","timothy","ronald","edward","jason","jeffrey","ryan",
	"jacob","gary","nicholas","eric","jonathan","stephen","larry","justin","scott","brandon",
	"benjamin","samuel","gregory","alexander","patrick","frank","raymond","jack","dennis","jerry",
	"tyler","aaron","jose","adam","henry","nathan","douglas","zachary","peter","kyle","walter",
	"ethan","jeremy","christian","keith","roger","noah","gerald","carl","terry","sean","austin",
	"arthur","lawrence","jesse","dylan","bryan","joe","jordan","billy","bruce","albert","willie",
	"gabriel","logan","alan","juan","wayne","roy","ralph","randy","eugene","vincent","russell",
	"louis","philip","johnny","bobby","harry","howard","victor","martin","ernest","phillip",
	"todd","jimmy","craig","shawn","clarence","chris","brad","derek","shane",
	"mary","patricia","jennifer","linda","elizabeth","barbara","susan","jessica","sarah","karen",
	"nancy","lisa","betty","margaret","sandra","ashley","dorothy","kimberly","emily","donna",
	"michelle","carol","amanda","melissa","deborah","stephanie","rebecca","laura","helen","sharon",
	"cynthia","kathleen","amy","shirley","angela","anna","brenda","pamela","nicole","ruth",
	"katherine","samantha","christine","emma","catherine","debra","virginia","rachel","carolyn",
	"janet","maria","heather","diane","julie","joyce","victoria","kelly","christina","joan",
	"evelyn","lauren","judith","olivia","frances","martha","cheryl","megan","andrea","hannah",
	"jacqueline","jean","alice","kathryn","gloria","teresa","doris","sara","janice",
	"julia","marie","madison","grace","judy","theresa","beverly","denise","marilyn","amber",
	"danielle","abigail","brittany","rose","diana","natalie","sophia","alexis","lori","kayla",
	"pewdiepie","markiplier","jacksepticeye","ninja","shroud","tfue","pokimane","ludwig",
	"xqc","jerma","stewie","quagmire","carter","cleveland",
	"mario","luigi","peach","bowser","link","zelda","samus","pikachu","charizard","sonic",
	"tails","knuckles","eggman","crash","spyro","ratchet","clank","sly","jak","daxter",
	"kratos","atreus","geralt","ciri","yennefer","triss","witcher","skyrim","dovahkiin",
	"master","chief","cortana","doomguy","isabelle","nook","slider","sans","papyrus",
	"undyne","alphys","toriel","asgore","flowey","mettaton","napstablook","frisk","chara",
	"steve","alex","creeper","enderman","zombie","skeleton","spider","villager","golem",
	"wither","ender","dragon","herobrine","notch","jeb","dinnerbone","grumm",
	"noob","bacon","hair","baconhair","guest","newbie","admin","mod","moderator","dev","developer",
	"builder","scripter","modeler","animator","designer","trader","collector","rich","pro","troller",
	"exploiter","hacker","scammer","phisher","griefer","teamkiller","camper","spawnkiller",
	"gates","jobs","wozniak","musk","bezos","zuckerberg","dorsey","page","brin","linus","torvalds",
	"stallman","dennis","ritchie","ken","thompson","bjarne","stroustrup","guido","rossum",
	"james","gosling","brendan","eich","anders","hejlsberg","john","carmack","gabe","newell",
	"todd","howard","hideo","kojima","shigeru","miyamoto","satoshi","yuji","naka",
	"zeus","hera","poseidon","hades","athena","apollo","artemis","ares","aphrodite","hermes",
	"hephaestus","demeter","dionysus","odin","thor","loki","freya","balder","tyr","heimdall",
	"frigg","jormungandr","fenrir","sleipnir","huginn","muninn","valkyrie","valhalla","asgard",
	"midgard","jotunheim","yggdrasil","ra","isis","osiris","horus","anubis","set","thoth",
	"bastet","sekhmet","ptah","sobek","nephthys","shiva","vishnu","brahma","ganesh","hanuman",
	"krishna","rama","durga","kali","lakshmi","saraswati","parvati","indra","agni","varuna",
	"london","paris","tokyo","berlin","madrid","rome","moscow","beijing","shanghai","mumbai",
	"delhi","cairo","istanbul","dubai","sydney","melbourne","toronto","vancouver","chicago",
	"boston","seattle","miami","dallas","houston","phoenix","denver","atlanta","detroit",
	"philadelphia","pittsburgh","portland","austin","orlando","vegas","york","angeles","francisco",
	"diego","antonio","jose","australia","canada","mexico","brazil","argentina","france",
	"germany","italy","spain","portugal","russia","china","japan","korea","india","indonesia",
	"england","scotland","ireland","wales","egypt","greece","turkey","poland","sweden","norway",
	"denmark","finland","netherlands","belgium","switzerland","austria","hungary","czech",
	"nike","adidas","puma","reebok","gucci","prada","chanel","versace","rolex","omega",
	"toyota","honda","ford","chevy","chevrolet","bmw","audi","mercedes","volkswagen","porsche",
	"ferrari","lamborghini","tesla","nissan","mazda","subaru","hyundai","kia","volvo","jeep",
	"coke","pepsi","sprite","fanta","mountain","dew","dr","pepper","red","bull","monster",
	"starbucks","mcdonalds","burger","kfc","subway","dominos","pizzahut","tacobell","wendys",
	"sony","samsung","lg","panasonic","philips","toshiba","intel","amd","nvidia","qualcomm",
}

-- ============================================================================
-- BIG DICTIONARY — frequency-ranked
-- ============================================================================

local DICT = {
	"the","be","to","of","and","a","in","that","have","i","it","for","not","on","with",
	"he","as","you","do","at","this","but","his","by","from","they","we","say","her","she",
	"or","an","will","my","one","all","would","there","their","what","so","up","out","if",
	"about","who","get","which","go","me","when","make","can","like","time","no","just",
	"him","know","take","people","into","year","your","good","some","could","them","see",
	"other","than","then","now","look","only","come","its","over","think","also","back",
	"after","use","two","how","our","work","first","well","way","even","new","want","because",
	"any","these","give","day","most","us","is","are","was","were","been","has","had","did",
	"does","doing","done","being","am","said","says","went","gone","going","goes","gets",
	"got","getting","made","making","makes","came","coming","comes","saw","seen","seeing",
	"sees","took","taken","taking","takes","gave","given","giving","gives","found","finding",
	"finds","told","telling","tells","asked","asking","asks","tried","trying","tries",
	"called","calling","calls","wanted","wanting","wants","needed","needing","needs","felt",
	"feeling","feels","left","leaving","leaves","put","putting","puts","brought","bringing",
	"brings","began","beginning","begins","kept","keeping","keeps","held","holding","holds",
	"wrote","writing","writes","stood","standing","stands","heard","hearing","hears",
	"meant","meaning","means","met","meeting","meets","ran","running","runs","paid","paying",
	"pays","sat","sitting","sits","spoke","speaking","speaks","lay","lying","lies","led",
	"leading","leads","grew","growing","grows","lost","losing","loses","fell","falling",
	"falls","sent","sending","sends","built","building","builds","understood","understanding",
	"understands","drew","drawing","draws","broke","breaking","breaks","spent","spending",
	"spends","cut","cutting","cuts","rose","rising","rises","drove","driving","drives",
	"bought","buying","buys","wore","wearing","wears","chose","choosing","chooses","sold",
	"selling","sells","read","reading","reads","walked","walking","walks","won","winning",
	"wins","caught","catching","catches","taught","teaching","teaches","thought","thinking",
	"thinks","knew","knowing","knows",
	"water","food","week","month","hour","minute","second","man","woman","child","boy","girl",
	"friend","family","home","house","room","door","car","road","city","country","world",
	"life","death","health","money","work","job","school","student","teacher","book","word",
	"language","story","question","answer","problem","idea","thing","place","case","point",
	"group","company","number","system","program","part","hand","eye","face","head","heart",
	"body","voice","name","love","hate","fear","hope","joy","sadness","anger","peace","war",
	"truth","lie","right","wrong","good","bad","big","small","long","short","high","low",
	"old","new","young","early","late","fast","slow","hard","easy","hot","cold","warm","cool",
	"dark","light","red","blue","green","yellow","black","white","brown","orange","pink",
	"purple","happy","sad","angry","tired","hungry","thirsty","bored","excited","nervous",
	"scared","afraid","brave","strong","weak","smart","stupid","funny","serious","kind","mean",
	"nice","rude","polite","friendly","helpful","useful","important","necessary","possible",
	"impossible","simple","complex","complicated","clean","dirty","messy","organized",
	"beautiful","ugly","pretty","handsome","cute","gorgeous","stunning","lovely","amazing",
	"incredible","wonderful","fantastic","excellent","perfect","terrible","awful","horrible",
	"disgusting","pleasant","unpleasant","comfortable","uncomfortable","interesting",
	"boring","exciting","dull","fun","entertaining","confusing","clear","obvious","hidden",
	"secret","public","private","personal","official","formal","casual","professional",
	"amateur","expert","skilled","talented","gifted","ordinary","special","unique","common",
	"rare","unusual","normal","strange","weird","odd","crazy","insane","sane","logical",
	"illogical","reasonable","unreasonable","fair","unfair","equal","unequal","similar",
	"different","same","opposite","related","unrelated","connected","separate","together",
	"alone","lonely","crowded","quiet","loud","noisy","silent","peaceful","violent",
	"dangerous","safe","risky","secure","insecure","stable","unstable","steady","shaky",
	"firm","soft","smooth","rough","sharp","blunt","pointed","round","square","flat",
	"curved","straight","bent","twisted","broken","fixed","repaired","damaged","ruined",
	"destroyed","created","invented","discovered","found","lost","missing",
	"today","tomorrow","yesterday","morning","afternoon","evening","night","midnight",
	"noon","monday","tuesday","wednesday","thursday","friday","saturday","sunday",
	"january","february","march","april","june","july","august","september","october",
	"november","december","weekend","weekday","decade","century","moment","instant",
	"soon","later","during","while","until","since","ago","already","still","yet","ever",
	"never","always","often","sometimes","rarely","seldom","usually","normally","frequently",
	"occasionally","constantly","recently","lately","eventually","finally","suddenly",
	"immediately","instantly",
	"hello","goodbye","please","sorry","yes","yeah","yep","nope","nah","maybe","okay",
	"sure","fine","great","awesome","welcome","cheers","congrats","congratulations","excuse",
	"pardon","apologies","farewell","hi","hey","yo","sup","howdy","greetings","goodnight",
	"father","mother","parent","parents","brother","sister","sibling","siblings","son",
	"daughter","children","kid","kids","baby","babies","families","grandfather",
	"grandmother","grandparent","grandson","granddaughter","uncle","aunt","cousin",
	"nephew","niece","husband","wife","spouse","partner","boyfriend","girlfriend",
	"friends","friendship","enemy","enemies","neighbor","neighbour","stranger","guest",
	"host","visitor","member","members","leader","follower","boss","employee","worker",
	"manager","owner","customer","client","patient","professor","principal","coach",
	"player","team","athlete","artist","writer","author","poet","musician","singer",
	"dancer","actor","actress","director","producer","driver","pilot","sailor","soldier",
	"officer","police","firefighter","chef","cook","waiter","waitress","cashier","clerk",
	"engineer","architect","scientist","researcher","analyst","programmer","developer",
	"designer","builder","mechanic","farmer","gardener","miner","fisherman","hunter",
	"guard","security","lawyer","judge","jury","witness","victim","criminal","thief",
	"robber","murderer","killer","hero","villain","savior",
	"eyes","ear","ears","nose","mouth","lip","lips","tooth","teeth","tongue","chin","cheek",
	"cheeks","forehead","eyebrow","eyelash","neck","throat","shoulder","shoulders","arm",
	"arms","elbow","wrist","hands","finger","fingers","thumb","nail","chest","back","stomach",
	"belly","waist","hip","hips","leg","legs","knee","knees","ankle","foot","feet","toe",
	"toes","skin","bone","bones","muscle","muscles","blood","brain","lung","lungs","liver",
	"kidney","spine","rib","ribs","joint","joints","bodies","healthy","sick","ill","illness",
	"disease","pain","ache","hurt","wound","injury","medicine","doctor","nurse","hospital",
	"clinic","treatment","cure","recovery","surgery","operation","checkup",
	"apartment","bedroom","bathroom","kitchen","living","dining","hallway","basement",
	"attic","garage","garden","yard","balcony","porch","roof","ceiling","floor","walls",
	"doors","windows","stairs","steps","elevator","table","chair","chairs","bed","beds",
	"couch","sofa","desk","shelf","shelves","cabinet","drawer","closet","mirror","lamp",
	"lights","bulb","switch","outlet","plug","cable","wire","phone","computer","laptop",
	"tablet","keyboard","mouse","screen","monitor","printer","camera","speaker",
	"headphones","earphones","radio","television","remote","clock","watch","alarm",
	"calendar","books","notebook","paper","pen","pencil","eraser","marker","ruler",
	"scissors","tape","glue","brush","paint","canvas","crayon","bag","backpack","suitcase",
	"box","package","parcel","envelope","letter","card","postcard","key","keys","lock",
	"padlock","wallet","purse","coin","coins","bill","bills","credit","debit","cash",
	"change","price","cost","value","worth","sale","discount","tax","receipt","invoice",
	"check","account","balance","payment","loan","debt","clothes","clothing","shirt",
	"shirts","pants","jeans","shorts","skirt","dress","dresses","jacket","coat","sweater",
	"hoodie","suit","tie","belt","socks","shoes","shoe","boots","hat","cap","gloves",
	"scarf","ring","bracelet","necklace","earring","glasses","sunglasses","makeup",
	"perfume","cologne","soap","shampoo","toothbrush","toothpaste","towel","tissue",
	"toilet","shower","bathtub","sink","faucet","comb","razor",
	"meal","breakfast","lunch","dinner","snack","dessert","bread","butter","cheese","milk",
	"cream","sugar","salt","pepper","oil","vinegar","sauce","rice","pasta","noodles",
	"beans","lentils","potato","potatoes","tomato","tomatoes","onion","onions","garlic",
	"carrot","carrots","broccoli","spinach","lettuce","cabbage","cucumber","corn","peas",
	"mushroom","mushrooms","apple","apples","banana","bananas","oranges","grape",
	"grapes","lemon","lemons","strawberry","strawberries","blueberry","blueberries","peach",
	"peaches","pear","pears","cherry","cherries","watermelon","pineapple","mango","chicken",
	"beef","pork","lamb","fish","salmon","tuna","shrimp","crab","lobster","meat","egg",
	"eggs","sandwich","burger","hamburger","pizza","hotdog","fries","chips","salad","soup",
	"stew","curry","candy","chocolate","cookie","cookies","cake","cakes","pie","pies",
	"donut","donuts","ice","coffee","tea","juice","soda","beer","wine","whiskey","vodka",
	"rum","drink","drinks","bottle","bottles","cup","cups","mug","glass","glasses","plate",
	"plates","bowl","bowls","spoon","spoons","fork","forks","knife","knives","chopsticks",
	"napkin","napkins","straw","straws","tray","pot","pan","kettle","oven","stove","fridge",
	"refrigerator","freezer","microwave","toaster","blender","mixer",
	"cities","towns","village","villages","countries","earth","sky","sun","moon","star",
	"stars","cloud","clouds","rain","snow","wind","storm","weather","season","spring",
	"summer","autumn","fall","winter","streets","roads","highway","avenue","lane","alley",
	"sidewalk","crosswalk","bridge","tunnel","park","parks","beach","beaches","mountain",
	"mountains","hill","hills","valley","valleys","forest","forests","woods","desert",
	"island","islands","lake","lakes","river","rivers","stream","creek","pond","ocean",
	"sea","bay","gulf","coast","shore","cliff","cave","caves","store","stores","shop",
	"shops","mall","market","supermarket","bakery","butcher","pharmacy","restaurant",
	"cafe","bar","pub","hotel","motel","hostel","inn","airport","station","bus","buses",
	"train","trains","subway","tram","taxi","cab","truck","trucks","van","bike","bicycle",
	"motorcycle","scooter","boat","boats","ship","ships","plane","planes","airplane",
	"helicopter","rocket","spacecraft","schools","college","university","library","museum",
	"theater","theatre","cinema","church","mosque","temple","synagogue","banks","post",
	"office","prison","jail","court","courtroom","embassy","consulate","government",
	"parliament","capitol",
	"faith","trust","doubt","happiness","conflict","freedom","liberty","justice","fairness",
	"equality","rights","duty","responsibility","honor","honour","pride","shame","guilt",
	"innocence","honesty","dishonesty","respect","disrespect","courtesy","rudeness",
	"kindness","cruelty","mercy","revenge","forgiveness","patience","impatience","courage",
	"cowardice","wisdom","knowledge","ignorance","intelligence","stupidity","talent","skill",
	"ability","power","strength","weakness","energy","effort","laziness","success","failure",
	"victory","defeat","loss","tie","luck","chance","fate","destiny","opportunity",
	"choice","decision","option","plan","strategy","tactic","method","approach","process",
	"procedure","structure","organization","order","chaos","disorder","balance","imbalance",
	"harmony","agreement","disagreement","argument","debate","discussion","conversation",
	"dialogue","monologue","speech","talk","issue","matter","subject","topic","theme",
	"concept","theory","hypothesis","fact","fiction","reality","fantasy","dream","dreams",
	"nightmare","memory","memories","past","present","future","history","tales","legend",
	"myth","mythology","religion","belief","atheism","science","philosophy","psychology",
	"sociology","biology","chemistry","physics","math","mathematics","geometry","algebra",
	"calculus","statistics","probability","economics","politics","democracy","republic",
	"monarchy","dictatorship","capitalism","socialism","communism","anarchy","laws",
	"rule","rules","regulation","policy","policies","constitution","amendment","statute",
	"contract","treaty","alliance","battle","fight","struggle","attack","defense","defence",
	"offense","offence","move","play","turn","round","match","game","games","sport","sports",
	"competition","contest","tournament","championship","league","club","gang","crew","band",
	"orchestra","choir","audience","crowd","society","community","culture","tradition",
	"custom","habit","ritual","ceremony","festival","holiday","vacation","celebration",
	"party","parties","wedding","funeral","birthday","anniversary","graduation","event",
	"occasion","gathering","seminar","workshop","class","course","lesson","lecture",
	"presentation",
	"north","south","east","west","left","down","forward","backward","inside",
	"outside","above","below","under","over","between","among","around","through","across",
	"along","against","toward","towards","away","near","far","close","distant","here",
	"everywhere","somewhere","anywhere","nowhere","front","side","top","bottom","middle",
	"center","centre","edge","corner","surface","beginning","end","start","finish","half",
	"whole","portion","piece","section",
	"someone","somebody","something","anyone","anybody","anything","everyone","everybody",
	"everything","nobody","nothing","myself","yourself","himself","herself","itself",
	"ourselves","yourselves","themselves","mine","yours","hers","ours","theirs","those",
	"each","every","both","either","neither","none","many","much","few","little",
	"several","enough","plenty","lots","loads","tons","dozens","hundreds","thousands",
	"millions","billions","trillions","quarter","third","percent","percentage","fraction",
	"decimal","numbers","digit","digits","figure","amount","quantity","sum","total",
	"average","median","maximum","minimum","range",
	"although","though","however","therefore","moreover","furthermore","otherwise",
	"besides","instead","anyway","regardless","meanwhile","nevertheless","nonetheless",
	"consequently","additionally","similarly","likewise","conversely","specifically",
	"particularly","especially","generally","typically","commonly","unless",
	"whereas","whether","nor","so","yet","for","since","as","if","than","which",
	"whom","whose","where","why","whenever","wherever","whatever","whoever",
	"whichever",
	"thing","things","stuff","item","items","object","objects","affair","affairs","business",
	"companies","firm","firms","corporation","institution","agency","department","division",
	"branch","unit","committee","board","council","panel","commission","bureau","service",
	"services","product","products","goods","merchandise","stock","supply","supplies",
	"material","materials","resource","resources","tool","tools","equipment","gear","device",
	"devices","machine","machines","mechanism","apparatus","instrument","instruments",
	"vehicle","vehicles","transport","transportation","communication","communications",
	"media","press","news","information","data","facts","details","particulars","specifics",
	"example","examples","instance","instances","sample","samples","specimen","specimens",
	"model","models","pattern","patterns","design","designs","style","styles","form","forms",
	"shape","shapes","type","types","kind","kinds","sort","sorts","category","categories",
	"classes","set","sets","collection","collections","series","sequence","orders","rank",
	"ranks","level","levels","grade","grades","stage","stages","phase","phases","step",
	"steps","points","places","position","positions","location","locations","site","sites",
	"spot","spots","area","areas","region","regions","zone","zones","district","districts",
	"sector","sectors","territory","territories","boundary","boundaries","border","borders",
	"frontier","frontiers","edges","limit","limits","limitation","limitations","restriction",
	"restrictions","condition","conditions","state","states","status","situation",
	"situations","circumstance","circumstances","environment","environments","context",
	"contexts","background","backdrop","setting","settings","scene","scenes","platform",
	"platforms","base","bases","foundation","foundations","ground","grounds","support",
	"supports","source","sources","origin","origins","root","roots","cause","causes",
	"reason","reasons","purpose","purposes","goal","goals","objective","objectives","target",
	"targets","aim","aims","intent","intention","intentions","motive","motives","motivation",
	"motivations","drive","drives","desire","desires","wish","wishes","want","wants","need",
	"needs","demand","demands","requirement","requirements","necessity","necessities",
	"essential","essentials","basic","basics","fundamental","fundamentals","core","focus",
	"focal",
	"absence","absolute","absorb","abstract","abundant","academic","accept","access",
	"accident","accompany","accomplish","accurate","accuse","achieve","acknowledge",
	"acquire","action","active","activity","actual","adapt","addition","additional",
	"address","adequate","adjust","administration","admire","admit","adopt","adult",
	"advance","advantage","adventure","advertise","advice","advise","affect","afford",
	"agency","agent","aggressive","ahead","aid","air","aircraft","airline","alarm",
	"album","alcohol","alive","allow","almost","along","alter","alternative","altogether",
	"amaze","ambition","ambulance","amuse","ancient","angle","animal","ankle","anniversary",
	"announce","annoy","annual","another","anxiety","anxious","apart","apologize",
	"appear","appearance","application","apply","appoint","appointment","appreciate",
	"approach","appropriate","approve","approximate","argue","arise","army","arrange",
	"arrangement","arrest","arrival","arrive","arrow","art","article","artistic","ashamed",
	"aside","ask","asleep","aspect","assess","assist","assistance","assistant","associate",
	"association","assume","assure","athlete","atmosphere","attach","attempt","attend",
	"attention","attitude","attract","attractive","audience","author","authority","automatic",
	"available","average","avoid","awake","award","aware","awareness","awful","awkward",
	"backward","bacteria","badly","baggage","balance","ball","balloon","ban","bandage",
	"bank","bar","barely","bargain","barrier","baseball","basis","basket","basketball",
	"bath","battery","battle","bean","bear","beard","beast","beat","beautiful","beauty",
	"become","beef","beg","behalf","behave","behavior","behind","belief","believe","bell",
	"belong","below","belt","bench","bend","beneath","benefit","beside","best","bet",
	"betray","better","beyond","bid","bill","billion","bind","biology","bird","birth",
	"birthday","bit","bite","bitter","blade","blame","blank","blanket","bleed","bless",
	"blind","block","blow","board","boat","boil","bold","bomb","bond","bone","boom","boot",
	"border","bore","born","borrow","boss","bother","bottle","bottom","bounce","bound",
	"bow","bowl","box","boy","branch","brand","brave","bread","break","breakfast","breast",
	"breath","breathe","breed","brick","brief","bright","brilliant","bring","broad",
	"broadcast","brother","brown","brush","budget","build","bullet","bunch","burden",
	"burn","burst","bury","bush","busy","butter","button","buy","cabin","cake","calculate",
	"calendar","call","calm","camp","campaign","canal","cancel","cancer","candidate",
	"candle","cap","capable","capacity","capital","captain","capture","carbon","card",
	"care","career","careful","careless","carpet","carrot","carry","cart","cash","cast",
	"castle","casual","cat","catch","category","cattle","ceiling","celebrate","cell",
	"central","ceremony","certain","certainly","chain","chair","chairman","challenge",
	"champion","chance","channel","chapter","character","characteristic","charge","charity",
	"charm","chart","chase","cheap","cheat","check","cheek","cheer","cheese","chemical",
	"chemistry","chest","chicken","chief","childhood","chip","chocolate","choice","choose",
	"chop","church","cigarette","cinema","circle","circuit","citizen","civil","civilian",
	"claim","class","classic","classroom","clear","clerk","clever","click","client",
	"climate","climb","clinic","clock","close","closet","cloth","cloud","clue","coal",
	"coast","coat","code","coffee","coin","cold","collapse","collar","colleague","collect",
	"college","color","comb","combine","comfort","command","comment","commercial","commit",
	"common","communicate","community","compare","compete","complain","complete","component",
	"compose","composition","compound","comprehensive","concentrate","concern","concert",
	"conclude","conclusion","conduct","conference","confess","confidence","confident",
	"confirm","conflict","confuse","confusion","congress","connect","connection","conscious",
	"consequence","consider","considerable","consist","constant","construct","construction",
	"consult","consume","contact","contain","container","content","contest","context",
	"continue","continuous","contrast","contribute","control","convenient","convert",
	"convince","cooperate","cope","copy","corn","corner","correct","correspond","cost",
	"cotton","cough","council","count","counter","county","couple","courage","course",
	"court","cousin","cover","cow","crack","craft","crash","cream","create","creation",
	"creative","creature","crime","criminal","crisis","critic","critical","criticism",
	"criticize","crop","cross","crowd","crucial","cruel","crush","cry","cultural","culture",
	"cup","cupboard","cure","curious","current","curtain","curve","custom","customer",
	"cycle","dad","daily","damage","damp","dance","danger","dare","darkness","data","date",
	"dead","deadline","deal","dear","debate","decade","decay","deceive","decent","decide",
	"declare","decline","decorate","decrease","deep","deeply","deer","defeat","defend",
	"define","definite","definitely","degree","delay","deliberate","delicate","delicious",
	"delight","deliver","delivery","demand","demonstrate","deny","depend","dependent",
	"deposit","depress","depth","derive","describe","description","desert","deserve",
	"desire","desk","despair","desperate","despite","destination","destroy","destruction",
	"detail","detect","determine","develop","development","devil","devote","diamond",
	"diary","dictionary","die","diet","differ","difference","difficult","difficulty","dig",
	"digital","dignity","dilemma","dinner","dip","direct","direction","directly","director",
	"dirt","disability","disagree","disappear","disappoint","disaster","discipline",
	"discount","discover","discovery","discuss","discussion","disease","disgust","dish",
	"disk","dismiss","display","distance","distant","distinct","distinguish","distribute",
	"district","disturb","divide","division","divorce","doctor","document","dog","doll",
	"dollar","domestic","dominate","double","doubt","downstairs","dozen","draft","drag",
	"drama","dramatic","draw","drawer","drawing","dream","dress","drink","drive","driver",
	"drop","drug","drum","drunk","dry","duck","due","dull","dump","during","dust","duty",
	"eager","earn","ease","easily","eastern","eat","economic","economy","edge","edit",
	"edition","editor","educate","education","effect","effective","efficient","effort",
	"eight","either","elbow","elderly","elect","election","electric","electricity",
	"electronic","elegant","element","else","elsewhere","email","embarrass","emerge",
	"emergency","emotion","emotional","emphasis","emphasize","employ","employee","employer",
	"employment","empty","enable","encounter","encourage","ending","enemy","engage",
	"engine","engineer","engineering","enjoy","enormous","enough","ensure","enter",
	"entertain","entertainment","enthusiasm","entire","entirely","entrance","entry",
	"envelope","environment","equally","equipment","equivalent","error","escape","essay",
	"essential","establish","estate","estimate","evaluate","evening","event","eventually",
	"evidence","evident","evil","exact","exactly","examine","example","exceed","excellent",
	"except","exception","exchange","excite","excited","exciting","exclude","excuse",
	"execute","executive","exercise","exhibit","exhibition","exist","existence","exit",
	"expand","expansion","expect","expectation","expense","expensive","experience",
	"experiment","expert","explain","explanation","explode","explore","explosion","export",
	"expose","express","expression","extend","extension","extent","external","extra",
	"extraordinary","extreme","extremely","eyebrow","facility","factor","factory","fail",
	"failure","fair","fairly","faith","fall","false","familiar","family","famous","fan",
	"fancy","fantastic","far","farm","farmer","fashion","fast","fat","fatal","fate",
	"father","fault","favor","favorite","feather","feature","federal","fee","feed","feel",
	"feeling","fellow","female","fence","festival","few","field","fierce","fight","figure",
	"file","fill","film","filter","final","finally","finance","financial","find","fine",
	"finger","finish","fire","firefighter","firm","first","fish","fisherman","fist","fit",
	"fix","flag","flame","flash","flat","flavor","flee","flesh","flight","float","flood",
	"floor","flour","flow","flower","fly","focus","fog","fold","folk","follow","following",
	"food","fool","foot","football","force","forecast","forehead","foreign","forest",
	"forever","forget","forgive","fork","form","formal","former","formula","fortune",
	"forward","foundation","fountain","fox","frame","free","freedom","freeze","frequent",
	"frequently","fresh","friendly","fright","frighten","front","frontier","frown","fruit",
	"frustrate","fuel","full","fully","fun","function","fund","funeral","furniture",
	"further","furthermore","gain","gallery","game","gang","gap","garage","garbage",
	"garden","garlic","gas","gate","gather","gathering","general","generally","generate",
	"generation","generous","genius","gentle","gentleman","genuine","geography","gesture",
	"ghost","giant","gift","girl","girlfriend","give","glad","glance","glass","global",
	"glove","glue","goal","goat","god","gold","golden","golf","good","goodbye","goose",
	"govern","government","governor","grab","grace","grade","gradual","graduate","grain",
	"grand","grant","grape","grass","grateful","grave","gray","great","greatly","greed",
	"green","greet","greeting","grey","grief","grin","grind","grip","grocery","ground",
	"group","grow","growth","guarantee","guard","guess","guest","guide","guilty","guitar",
	"gun","guy","habit","hair","half","hall","hammer","hand","handful","handle","handsome",
	"hang","happen","happiness","happy","harbor","hard","hardly","harm","harmony","harsh",
	"harvest","hat","hate","head","headache","headline","headquarters","heal","health",
	"healthy","hear","hearing","heart","heat","heaven","heavy","heel","height","hello",
	"help","helpful","hence","her","herb","here","heritage","hero","hers","herself","hide",
	"high","highly","highway","hill","him","himself","hire","his","historic","historical",
	"history","hit","hobby","hold","hole","holiday","holy","home","homeless","honest",
	"honesty","honey","honor","hook","hope","hopeful","horizon","horn","horrible","horror",
	"horse","hospital","host","hostile","hot","hotel","hour","house","household","housing",
	"how","however","hug","huge","human","humanity","humble","humor","humorous","hundred",
	"hunger","hungry","hunt","hunter","hurricane","hurry","hurt","husband","hut","ice",
	"idea","ideal","identical","identify","identity","idle","if","ignore","ill","illegal",
	"illness","illustrate","image","imagination","imagine","immediate","immediately",
	"immigrant","impact","imply","import","importance","impose","impress","impression",
	"impressive","improve","improvement","inch","incident","include","income","increase",
	"incredible","indeed","independent","index","indicate","individual","industrial",
	"industry","inevitable","infant","infect","infection","influence","inform","informal",
	"information","initial","initiative","injure","injury","inner","innocent","innovation",
	"input","inquire","inquiry","insect","insert","inside","insight","insist","inspect",
	"inspire","install","instance","instant","instantly","instead","institute","institution",
	"instruction","instructor","instrument","insurance","intelligent","intend","intense",
	"intention","interaction","interest","interested","interesting","internal",
	"international","internet","interpret","interrupt","interval","interview","into",
	"introduce","introduction","invade","invasion","invent","invention","invest",
	"investigate","investment","invitation","invite","involve","iron","island","isolate",
	"issue","item","itself","jacket","jail","jar","jaw","jazz","jealous","jeans","jet",
	"jewelry","job","join","joint","joke","journal","journalist","journey","joy","judge",
	"judgment","juice","jump","junior","jury","just","justice","justify","keen","keep",
	"key","keyboard","kick","kid","kill","killer","kind","king","kingdom","kiss","kitchen",
	"knee","knife","knock","know","knowledge","known","label","labor","laboratory","lack",
	"ladder","lady","lake","lamp","land","landscape","lane","language","lap","large",
	"largely","laser","last","late","lately","later","latter","laugh","launch","laundry",
	"law","lawn","lawsuit","lawyer","lay","layer","lazy","lead","leader","leadership",
	"leading","leaf","league","lean","learn","learning","least","leather","leave","lecture",
	"left","leg","legal","legend","legislation","legitimate","lemon","lend","length","lens",
	"less","lesson","let","letter","level","liberal","liberty","library","license","lid",
	"lie","life","lifestyle","lifetime","lift","light","like","likely","limb","limit",
	"limitation","line","link","lip","liquid","list","listen","literature","little","live",
	"lively","living","load","loan","local","locate","location","lock","log","logic",
	"logical","lonely","long","look","loop","loose","lose","loss","lost","lot","loud",
	"love","lovely","lover","low","lower","luck","lucky","lunch","lung","machine","mad",
	"magazine","magic","mail","main","mainly","maintain","major","majority","make","male",
	"mall","man","manage","management","manager","manner","manufacturer","many","map",
	"march","margin","mark","market","marketing","marriage","married","marry","mask","mass",
	"massive","master","match","mate","material","math","matter","maximum","may","maybe",
	"mayor","meal","mean","meaning","meaningful","means","meantime","measure","measurement",
	"meat","mechanic","medical","medicine","medium","meet","meeting","melt","member",
	"membership","memory","mental","mention","menu","mere","merely","mess","message","metal",
	"method","middle","midnight","might","mild","mile","military","milk","million","mind",
	"mine","mineral","minimum","minister","minor","minority","minute","miracle","mirror",
	"miss","missile","missing","mission","mistake","mix","mixture","mobile","mode","model",
	"moderate","modern","modest","moment","money","monitor","month","mood","moon","moral",
	"more","moreover","morning","most","mostly","mother","motion","motor","mount","mountain",
	"mouse","mouth","move","movement","movie","much","mud","multiple","murder","muscle",
	"museum","music","musical","musician","must","mutual","my","myself","mysterious",
	"mystery","myth","nail","naked","name","narrow","nation","national","native","natural",
	"naturally","nature","navy","near","nearby","nearly","neat","necessary","neck","need",
	"negative","neglect","negotiate","neighbor","neighborhood","neither","nerve","nervous",
	"nest","net","network","neutral","never","nevertheless","new","newly","news","newspaper",
	"next","nice","night","nightmare","nine","nobody","nod","noise","noisy","none","nonsense",
	"noon","nor","normal","normally","north","northern","nose","note","notebook","nothing",
	"notice","notion","novel","now","nowhere","nuclear","number","numerous","nurse","nut",
	"obey","object","objection","objective","obligation","observation","observe","obtain",
	"obvious","obviously","occasion","occasional","occasionally","occupy","occur","ocean",
	"odd","odds","off","offend","offense","offer","office","officer","official","often",
	"oil","okay","old","once","ongoing","onion","online","only","onto","open","opening",
	"operate","operation","opinion","opponent","opportunity","oppose","opposite","opposition",
	"option","orange","order","ordinary","organ","organic","organization","organize","origin",
	"original","originally","other","otherwise","ought","our","ours","ourselves","outcome",
	"outdoor","outer","outline","output","outside","outstanding","oven","over","overall",
	"overcome","overseas","owe","own","owner","ownership","pace","pack","package","page",
	"pain","painful","paint","painter","painting","pair","palace","pale","palm","panel",
	"panic","paper","parent","park","parking","participant","participate","participation",
	"particular","particularly","partly","partner","partnership","pass","passage","passenger",
	"passion","passport","past","path","patience","patient","pause","pay","payment","peace",
	"peaceful","peak","peer","pen","penalty","pencil","pepper","per","perceive","percentage",
	"perception","perfect","perfectly","perform","performance","perhaps","period","permanent",
	"permission","permit","person","personality","personally","personnel","perspective",
	"persuade","pet","phenomenon","philosophy","photo","photograph","photographer","phrase",
	"physical","physically","piano","pick","picture","pile","pilot","pin","pine","pipe",
	"pitch","plain","planet","planning","plant","plastic","platform","play","player",
	"pleasant","please","pleased","pleasure","plenty","plot","plus","pocket","poem","poet",
	"poetry","point","poison","pole","policy","polish","polite","political","politician",
	"politics","poll","pollution","pool","poor","pop","popular","population","port","portion",
	"portrait","pose","position","positive","possess","possession","possibility","possibly",
	"post","poster","pot","potato","potential","pound","pour","poverty","powder","power",
	"powerful","practical","practice","praise","pray","prayer","precise","precisely",
	"predict","prefer","preference","pregnant","preparation","prepare","presence","present",
	"preserve","president","press","pressure","pretend","pretty","prevent","previous",
	"previously","price","pride","priest","primarily","primary","prime","prince","princess",
	"principal","principle","print","prior","priority","prison","prisoner","privacy",
	"privilege","prize","probable","probably","procedure","proceed","process","produce",
	"producer","product","production","profession","professional","profile","profit",
	"progress","project","promise","promote","promotion","prompt","proof","proper","properly",
	"property","proportion","proposal","propose","prospect","protect","protection","protein",
	"protest","proud","prove","provide","province","provision","public","publication",
	"publicly","publish","publisher","pull","pump","punish","punishment","pupil","purchase",
	"pure","purple","purpose","pursue","push","qualify","quality","quantity","queen",
	"quick","quickly","quiet","quietly","quit","quite","quote","race","racial","rack",
	"radical","radio","rage","raid","rail","rain","raise","range","rank","rapid","rapidly",
	"rare","rarely","rate","rather","rating","ratio","raw","reach","react","reaction",
	"reader","reading","ready","real","reality","realize","really","realm","rear","reason",
	"reasonable","rebel","recall","receive","recent","recently","reception","recipe",
	"recognition","recognize","recommend","record","recording","recover","recovery","recruit",
	"red","reduce","reduction","refer","reference","reflect","reform","refuse","regard",
	"regarding","regardless","regime","region","regional","register","regret","regular",
	"regularly","regulate","regulation","reinforce","reject","relate","relation",
	"relationship","relative","relatively","relax","release","relevant","reliable","relief",
	"religion","religious","rely","remain","remainder","remaining","remarkable","remember",
	"remind","remote","remove","render","rent","repair","repeat","replace","reply","report",
	"reporter","represent","representative","reputation","request","require","requirement",
	"rescue","research","researcher","resemble","reserve","resident","resign","resist",
	"resistance","resolve","resort","resource","respect","respond","response",
	"responsibility","responsible","rest","restaurant","restore","restrict","restriction",
	"result","resume","retail","retain","retire","retirement","return","reveal","revenue",
	"reverse","review","revolution","reward","rhythm","rice","rich","rid","ride","rider",
	"ridiculous","right","ring","rise","risk","risky","river","road","robot","rock","rocket",
	"role","roll","romantic","roof","room","root","rope","rose","rough","roughly","round",
	"route","routine","row","royal","rub","rubber","rude","ruin","rule","ruler","rumor",
	"run","runner","running","rural","rush","sacred","sad","sadness","safe","safely",
	"safety","sail","sailor","sake","salad","salary","sale","sales","salt","same","sample",
	"sand","satisfaction","satisfy","saturday","sauce","save","saving","say","scale",
	"scandal","scene","schedule","scheme","scholar","scholarship","school","science",
	"scientific","scientist","scope","score","scream","screen","sea","search","season",
	"seat","second","secret","secretary","section","sector","secure","security","see",
	"seed","seek","seem","seemingly","select","selection","self","sell","seller","semester",
	"senate","senator","send","senior","sense","sensitive","sentence","separate",
	"separation","sequence","series","serious","seriously","servant","serve","service",
	"session","set","setting","settle","settlement","seven","several","severe","sex",
	"sexual","shade","shadow","shake","shall","shame","shape","share","sharp","she","shed",
	"sheep","sheer","sheet","shelf","shell","shelter","shift","shine","ship","shirt",
	"shock","shoe","shoot","shooting","shop","shopping","shore","short","shortly","shot",
	"should","shoulder","shout","show","shower","shut","shy","sick","side","sigh","sight",
	"sign","signal","signature","significance","significant","silence","silent","silly",
	"silver","similar","similarly","simple","simply","sin","since","sing","singer","single",
	"sink","sir","sister","sit","site","situation","six","size","ski","skill","skilled",
	"skin","skip","skirt","sky","slave","sleep","slice","slide","slight","slightly","slip",
	"slow","slowly","small","smart","smell","smile","smoke","smooth","snake","snap","snow",
	"soap","soccer","social","society","sock","soft","software","soil","solar","soldier",
	"sole","solid","solution","solve","some","somebody","someday","somehow","someone",
	"something","sometime","sometimes","somewhat","somewhere","son","song","soon",
	"sophisticated","sorry","sort","soul","sound","soup","source","south","southern",
	"space","spare","speak","speaker","special","specialist","species","specific",
	"specifically","speed","spell","spend","spending","sphere","spin","spirit","spiritual",
	"spite","split","spoken","sponsor","sport","spot","spread","spring","square","squeeze",
	"stability","stable","staff","stage","stain","stair","stake","stand","standard","star",
	"stare","start","state","statement","station","statistics","status","stay","steady",
	"steal","steam","steel","step","stick","stiff","still","stir","stock","stomach","stone",
	"stop","storage","store","storm","story","straight","strain","strange","stranger",
	"strategic","strategy","stream","street","strength","strengthen","stress","stretch",
	"strict","strike","string","strip","stroke","strong","strongly","structure","struggle",
	"student","studio","study","stuff","stupid","style","subject","submit","subsequent",
	"substance","substantial","substitute","succeed","success","successful","successfully",
	"such","sudden","suddenly","suffer","sufficient","sugar","suggest","suggestion","suit",
	"suitable","sum","summary","summer","summit","sun","sunday","super","superior",
	"supermarket","supply","support","supporter","suppose","sure","surely","surface",
	"surgeon","surgery","surprise","surprised","surprising","surround","survey","survive",
	"survivor","suspect","sustain","swear","sweep","sweet","swim","swing","switch","symbol",
	"sympathy","symptom","system","table","tablet","tackle","tag","tail","take","tale",
	"talent","talk","tall","tank","tap","tape","target","task","taste","tax","taxi","tea",
	"teach","teacher","teaching","team","tear","technical","technique","technology","teen",
	"teenager","telephone","telescope","television","tell","temperature","temporary","tend",
	"tendency","tennis","tension","tent","term","terrible","territory","terror","terrorist",
	"test","text","thank","that","theater","their","them","theme","themselves","then",
	"theory","therapy","there","therefore","these","they","thick","thin","thing","think",
	"thinking","third","thirty","this","those","though","thought","thousand","threat",
	"threaten","three","throat","through","throughout","throw","thumb","thunder","thus",
	"ticket","tie","tight","time","tiny","tip","tire","tired","title","tobacco","today",
	"toe","together","tomato","tomorrow","tone","tongue","tonight","too","tool","tooth",
	"top","topic","total","totally","touch","tough","tour","tourist","tournament","toward",
	"towards","tower","town","toy","trace","track","trade","tradition","traditional",
	"traffic","tragedy","trail","train","training","transaction","transfer","transform",
	"transition","translate","transport","transportation","trap","travel","treat","treatment",
	"treaty","tree","trend","trial","tribe","trick","trip","troop","trouble","truck","true",
	"truly","trust","truth","try","tube","tune","tunnel","turn","twelve","twenty","twice",
	"twin","two","type","typical","typically","ugly","ultimate","ultimately","unable",
	"uncle","under","undergo","understand","understanding","unemployment","unexpected",
	"unfair","unfortunately","unhappy","uniform","union","unique","unit","united","unity",
	"universal","universe","university","unknown","unless","unlike","unlikely","until",
	"unusual","up","upon","upper","upset","urban","urge","us","use","used","useful","user",
	"usual","usually","utility","vacation","vague","valid","valley","valuable","value",
	"van","variable","variety","various","vary","vast","vegetable","vehicle","venture",
	"version","very","vessel","veteran","via","victim","victory","video","view","viewer",
	"village","violence","violent","virtual","virtue","visible","vision","visit","visitor",
	"visual","vital","voice","volume","volunteer","vote","voter","voyage","wage","wait",
	"wake","walk","wall","wander","want","war","warm","warn","warning","wash","waste",
	"watch","water","wave","way","weak","weakness","wealth","wealthy","weapon","wear",
	"weather","wedding","week","weekend","weekly","weigh","weight","welcome","welfare",
	"well","west","western","wet","what","whatever","when","whenever","where","whereas",
	"wherever","whether","which","while","whisper","white","who","whoever","whole","whom",
	"whose","why","wide","widely","widespread","wife","wild","will","willing","win","wind",
	"window","wine","wing","winner","winter","wipe","wire","wise","wish","with","withdraw",
	"within","without","witness","woman","wonder","wonderful","wood","wooden","wool","word",
	"work","worker","working","world","worry","worse","worship","worst","worth","would",
	"wound","wrap","write","writer","writing","wrong","yard","yeah","year","yellow","yes",
	"yesterday","yet","yield","you","young","your","yours","yourself","youth","zone",
}

-- ============================================================================
-- EXTRA COMMON WORDS — suffix wordlist (protects valid words from autocorrect)
-- ============================================================================

local EXTRA_WORDS = {
	-- Common chat words and valid short words that must never be fuzzy-corrected.
	"dude","bro","bruh","mate","man","girl","guy","guys","yall","ya","nah","nope","yep","yeah","yup",
	"okay","ok","cool","nice","great","awesome","sure","maybe","whatever","literally","actually",
	"roblox","obby","obbies","obbyist","noob","noobs","newbie","avatar","avatars","blox",
	"gamepass","gamepasses","gameplay","respawn","spawn","spawning","server","servers",
	-- More everyday chat, gaming, and Roblox vocabulary.
	"obby","tycoon","simulator","simulators","roleplay","rp","npc","npcs","afk","brb","gg","wp",
	"pls","please","thx","thanks","thankyou","welcome","welp","fr","ngl","imo","idk","ik","ikr","btw","omg","omw","irl","rn",
	"bc","cuz","coz","gonna","wanna","gotta","kinda","sorta","lemme","gimme","dunno","alright","alr","aight",
	"brother","sister","everyone","everybody","someone","anyone","nobody","something","anything","nothing","somewhere","anywhere",
	"message","messages","messaging","chatting","chatted","texting","texted","typing","typed","autocorrect","spellcheck","dictionary",
	"obbying","parkour","checkpoint","checkpoints","leaderboard","leaderboards","badges","badge","quest","quests","mission","missions",
	"inventory","inventories","equipped","equipping","unequip","unequipped","trading","traded","trade","trades","trader","traders",
	"currency","coins","gems","cash","bucks","tokens","upgrade","upgrades","upgrading","upgraded","leveling","leveled",
	"tutorial","settings","controls","mobile","tablet","keyboard","touchscreen","sensitivity","graphics","laggy","lagging",
	"disconnect","disconnected","reconnect","reconnected","connection","ping","fps","loading","loaded","crashing","crashed",
	"private","public","friendship","friendlist","friend","friends","follower","followers","following","unfollow",
	"skin","skins","outfit","outfits","accessory","accessories","emote","emotes","animation","animations","animationpack",
	"moderator","moderators","admin","admins","owner","owners","developer","developers","creator","creators",
	"obby","bedwars","doors","brookhaven","adoptme","bloxburg","dressup","tower","defense","sim",
	"annoying","annoyingly","enjoying","enjoyable",
	"amazing","amusing","annoyed","annoyance",
	"asking","answering","appearing","arriving","avoiding",
	"baking","balancing","banging","barking","bathing","battling",
	"begging","believing","belonging","bending","betting","biting","blaming",
	"bleeding","blessing","blinking","blocking","blowing","boarding","boiling",
	"bombing","booking","boring","borrowing","bothering","bouncing","bowing",
	"breaking","breathing","breeding","bringing","brushing","building","bumping",
	"burning","bursting","burying","buying","calling","camping","canceling",
	"caring","carrying","catching","causing","celebrating","changing","charging",
	"chasing","chatting","checking","cheering","chewing","choosing","cleaning",
	"climbing","closing","collecting","combining","coming","commanding","comparing",
	"competing","complaining","completing","concentrating","concerning","confusing",
	"connecting","considering","consisting","containing","continuing","cooking",
	"cooling","copying","correcting","counting","covering","cracking","crashing",
	"crawling","creating","crossing","crying","curing","curving","cutting",
	"damaging","dancing","daring","dating","dealing","debating","deciding",
	"decreasing","defeating","defending","defining","delaying","delivering",
	"demanding","denying","depending","describing","deserving","designing",
	"desiring","destroying","developing","differing","digging","disappearing",
	"discovering","discussing","disliking","dividing","doing","doubling",
	"doubting","dragging","drawing","dreaming","dressing","drinking","driving",
	"dropping","drying","dumping","earning","eating","echoing","editing",
	"educating","electing","emptying","ending","entering","escaping",
	"examining","existing","expanding","expecting","explaining","exploring",
	"expressing","extending","facing","fading","failing","falling","farming",
	"fastening","favoring","fearing","feeding","feeling","fighting","filling",
	"finding","finishing","fitting","fixing","flashing","floating","flowing",
	"flying","folding","following","forbidding","forcing","forgetting","forgiving",
	"forming","freezing","frightening","frying","gathering","getting","giving",
	"glowing","going","grabbing","greeting","growing","guessing","guiding",
	"hanging","happening","hating","having","healing","hearing","heating",
	"helping","hiding","hitting","holding","hoping","hugging","hurrying",
	"hurting","imagining","improving","including","increasing","informing",
	"injuring","insisting","inspecting","inspiring","installing","intending",
	"interrupting","introducing","inventing","inviting","involving","joining",
	"joking","jumping","keeping","kicking","killing","kissing","knocking",
	"knowing","landing","lasting","laughing","launching","laying","leading",
	"leaking","leaning","learning","leaving","lending","letting","licking",
	"lifting","liking","limiting","listening","living","loading","locking",
	"looking","losing","loving","lying","making","managing","marking",
	"marrying","matching","mattering","measuring","meeting","melting","mentioning",
	"mixing","moving","naming","needing","noticing","obeying","offering",
	"opening","operating","ordering","organizing","owning","packing","painting",
	"parking","passing","pausing","paying","performing","permitting","persuading",
	"picking","planning","playing","pleasing","pointing","pouring","practicing",
	"praising","praying","preferring","preparing","presenting","pretending",
	"preventing","printing","producing","promising","promoting","protecting",
	"proving","providing","pulling","punishing","pushing","putting","questioning",
	"quitting","racing","raining","raising","reaching","reading","realizing",
	"receiving","recognizing","recommending","recording","recovering","reducing",
	"referring","refusing","regretting","rejecting","relating","relaxing",
	"releasing","remaining","remembering","reminding","removing","repairing",
	"repeating","replacing","replying","reporting","representing","requesting",
	"requiring","resembling","reserving","resisting","resolving","respecting",
	"responding","resting","restoring","resulting","retaining","retiring",
	"returning","revealing","reversing","reviewing","riding","ringing","rising",
	"risking","rolling","rubbing","ruining","ruling","running","rushing",
	"sailing","satisfying","saving","saying","scaring","scattering","scoring",
	"screaming","searching","seating","seeing","seeking","seeming","selling",
	"sending","serving","setting","settling","shaking","shaping","sharing",
	"shaving","sheltering","shifting","shining","shipping","shocking","shooting",
	"shopping","shouting","showing","shrinking","shutting","singing","sinking",
	"sitting","skating","skiing","sleeping","sliding","slipping","smelling",
	"smiling","smoking","sneaking","sneezing","snoring","snowing","soaking",
	"solving","sorting","sounding","speaking","spelling","spending","spilling",
	"spinning","splitting","spoiling","spreading","springing","standing","staring",
	"starting","staying","stealing","stepping","sticking","stinking","stirring",
	"stomping","stopping","storing","straightening","stretching","striking",
	"stripping","struggling","studying","stuffing","succeeding","suffering",
	"suggesting","supplying","supporting","supposing","surprising","surrounding",
	"surviving","swallowing","swearing","sweeping","swimming","swinging","switching",
	"tasting","teaching","tearing","telling","tempting","testing","thanking",
	"thawing","thinking","threatening","throwing","tickling","tidying","tightening",
	"timing","tipping","tiring","touching","touring","tracing","tracking","trading",
	"training","transferring","translating","trapping","traveling","treating",
	"tricking","tripping","trusting","trying","turning","tying","understanding",
	"uniting","unlocking","using","valuing","vanishing","visiting","waiting",
	"waking","walking","wandering","wanting","warming","warning","washing",
	"wasting","watching","watering","waving","wearing","weaving","weeping",
	"weighing","welcoming","whispering","whistling","winning","wiping","wishing",
	"wondering","working","worrying","wrapping","writing","yelling","yielding",
	"amazed","amused","asked","answered","appeared","arrived",
	"avoided","baked","balanced","barked","battled","begged","believed",
	"belonged","bent","bit","bled","blinked","blocked","blowed","boiled",
	"booked","bored","borrowed","bothered","bounced","bowed","broke",
	"breathed","bred","brushed","built","bumped","burned","burst","buried",
	"bought","called","camped","canceled","cared","carried","caught","caused",
	"celebrated","changed","charged","chased","chatted","checked","cheered",
	"chewed","chose","cleaned","climbed","closed","collected","combined",
	"came","compared","competed","complained","completed","concentrated",
	"confused","connected","considered","consisted","contained","continued",
	"cooked","cooled","copied","corrected","counted","covered","cracked",
	"crashed","crawled","created","crossed","cried","cured","curved","cut",
	"damaged","danced","dared","dated","dealt","debated","decided","decreased",
	"defeated","defended","defined","delayed","delivered","demanded","denied",
	"depended","described","deserved","designed","desired","destroyed","developed",
	"differed","dug","disappeared","discovered","discussed","disliked","divided",
	"did","doubled","doubted","dragged","drew","dreamed","dressed","drank",
	"drove","dropped","dried","dumped","earned","ate","echoed","edited",
	"educated","elected","emptied","ended","enjoyed","entered","escaped","examined",
	"existed","expanded","expected","explained","explored","expressed","extended",
	"faced","faded","failed","fell","farmed","fastened","favored","feared",
	"fed","felt","fought","filled","found","finished","fit","fixed","flashed",
	"floated","flowed","flew","folded","followed","forbade","forced","forgot",
	"forgave","formed","froze","frightened","fried","gathered","got","gave",
	"glowed","went","grabbed","greeted","grew","guessed","guided","hung",
	"happened","hated","had","healed","heard","heated","helped","hid","hit",
	"held","hoped","hugged","hurried","hurt","imagined","improved","included",
	"increased","informed","injured","insisted","inspected","inspired","installed",
	"intended","interrupted","introduced","invented","invited","involved","joined",
	"joked","jumped","kept","kicked","killed","kissed","knocked","knew","landed",
	"lasted","laughed","launched","laid","led","leaked","leaned","learned","left",
	"lent","let","licked","lifted","liked","limited","listened","lived","loaded",
	"locked","looked","lost","loved","lay","made","managed","marked","married",
	"matched","mattered","measured","met","melted","mentioned","mixed","moved",
	"named","needed","noticed","obeyed","offered","opened","operated","ordered",
	"organized","owned","packed","painted","parked","passed","paused","paid",
	"performed","permitted","persuaded","picked","planned","played","pleased",
	"pointed","poured","practiced","praised","prayed","preferred","prepared",
	"presented","pretended","prevented","printed","produced","promised","promoted",
	"protected","proved","provided","pulled","punished","pushed","put","questioned",
	"quit","raced","rained","raised","reached","read","realized","received",
	"recognized","recommended","recorded","recovered","reduced","referred","refused",
	"regretted","rejected","related","relaxed","released","remained","remembered",
	"reminded","removed","repaired","repeated","replaced","replied","reported",
	"represented","requested","required","resembled","reserved","resisted","resolved",
	"respected","responded","rested","restored","resulted","retained","retired",
	"returned","revealed","reversed","reviewed","rode","rang","rose","risked",
	"rolled","rubbed","ruined","ruled","ran","rushed","sailed","satisfied","saved",
	"said","scared","scattered","scored","screamed","searched","seated","saw",
	"seemed","sold","sent","served","set","settled","shook","shaped","shared",
	"shaved","sheltered","shifted","shone","shipped","shocked","shot","shopped",
	"shouted","showed","shrank","shut","sang","sank","sat","skated","skied",
	"slept","slid","slipped","smelled","smiled","smoked","snuck","sneezed",
	"snored","snowed","soaked","solved","sorted","sounded","spoke","spelled",
	"spent","spilled","spun","split","spoiled","spread","sprang","stood","stared",
	"started","stayed","stole","stepped","stuck","stank","stirred","stomped",
	"stopped","stored","straightened","stretched","struck","stripped","struggled",
	"studied","stuffed","succeeded","suffered","suggested","supplied","supported",
	"supposed","surprised","surrounded","survived","swallowed","swore","swept",
	"swam","swung","switched","tasted","taught","tore","told","tempted","tested",
	"thanked","thawed","thought","threatened","threw","tickled","tidied","tightened",
	"timed","tipped","tired","touched","toured","traced","tracked","traded",
	"trained","transferred","translated","trapped","traveled","treated","tricked",
	"tripped","trusted","tried","turned","tied","understood","united","unlocked",
	"used","valued","vanished","visited","waited","woke","walked","wandered",
	"wanted","warmed","warned","washed","wasted","watched","watered","waved",
	"wore","wove","wept","weighed","welcomed","whispered","whistled","won",
	"wiped","wished","wondered","worked","worried","wrapped","wrote","yelled",
	"yielded",
	"absolutely","actually","additionally","almost","already","also","always",
	"angrily","annually","anxiously","apparently","approximately","automatically",
	"badly","barely","basically","beautifully","bravely","briefly","brightly",
	"brilliantly","busily","calmly","carefully","carelessly","certainly","cheaply",
	"clearly","cleverly","closely","commonly","completely","constantly","correctly",
	"crazily","creatively","critically","curiously","currently","daily","dangerously",
	"deeply","definitely","deliberately","delicately","differently","directly",
	"dramatically","easily","effectively","efficiently","elsewhere","emotionally",
	"enormously","entirely","equally","especially","essentially","eventually",
	"exactly","excitedly","extremely","fairly","faithfully","famously","fast",
	"finally","firmly","fluently","formally","fortunately","frankly","freely",
	"frequently","friendly","fully","generally","gently","gladly","globally",
	"gradually","greatly","happily","hard","hardly","healthily","heavily","helpfully",
	"highly","honestly","hopefully","horribly","however","humbly","hurriedly",
	"immediately","importantly","incredibly","indeed","independently","informally",
	"instantly","intelligently","internationally","jointly","joyfully","just",
	"kindly","largely","lately","lazily","legally","lightly","likely","literally",
	"lively","locally","logically","lonely","loudly","lovely","luckily","madly",
	"mainly","manually","massively","maybe","mentally","merely","mildly","monthly",
	"moreover","mostly","naturally","nearly","neatly","necessarily","negatively",
	"nervously","nevertheless","newly","nicely","normally","notably","obviously",
	"occasionally","officially","only","openly","originally","otherwise","patiently",
	"perfectly","personally","physically","plainly","pleasantly","politely","poorly",
	"positively","possibly","potentially","powerfully","precisely","previously",
	"primarily","probably","professionally","properly","proudly","publicly","quickly",
	"quietly","quite","randomly","rapidly","rarely","readily","really","recently",
	"regularly","repeatedly","reportedly","responsibly","richly","right","roughly",
	"sadly","safely","secretly","seldom","separately","seriously","severely","sharply",
	"shortly","significantly","silently","similarly","simply","sincerely","slightly",
	"slowly","smoothly","softly","solely","sometimes","somewhat","soon","specifically",
	"steadily","still","strangely","strictly","strongly","successfully","suddenly",
	"surprisingly","surely","sweetly","swiftly","technically","temporarily","terribly",
	"thankfully","then","there","therefore","thoroughly","tightly","today","together",
	"tomorrow","tonight","totally","traditionally","truly","typically","ultimately",
	"unbelievably","uncomfortably","under","undoubtedly","unexpectedly","unfortunately",
	"unhappily","universally","unlikely","unnecessarily","unusually","upstairs",
	"usually","utterly","vaguely","vastly","verbally","very","violently","visually",
	"vividly","warmly","weakly","weekly","well","widely","wildly","wisely","wonderfully",
	"worldwide","worryingly","wrongly","yearly","yesterday",
	"action","addition","admiration","admission","adoption","attention","attraction",
	"celebration","collection","combination","communication","competition","completion",
	"concentration","conclusion","condition","confusion","connection","consideration",
	"construction","contribution","conversation","correction","decision","definition",
	"description","destination","determination","direction","discussion","education",
	"election","emotion","explanation","expression","frustration","generation",
	"graduation","illustration","imagination","impression","information","innovation",
	"instruction","introduction","invitation","location","mention","mission","motivation",
	"nation","observation","occasion","operation","opinion","organization","permission",
	"persuasion","pollution","population","position","prediction","preparation",
	"presentation","production","promotion","pronunciation","protection","publication",
	"question","reaction","realization","recognition","recommendation","recreation",
	"reduction","reflection","relation","relaxation","repetition","reputation","reservation",
	"resolution","revision","revolution","satisfaction","selection","situation","solution",
	"suggestion","television","temptation","transportation","vacation","variation","version",
	"vision","excitement","agreement","achievement",
	"amazement","amusement","announcement","apartment","argument","assignment","basement",
	"building","comment","commitment","compliment","component","department",
	"development","document","element","environment","equipment","establishment","experiment",
	"government","improvement","instrument","investment","management","measurement","moment",
	"movement","payment","placement","replacement","requirement","retirement","settlement",
	"statement","treatment","darkness","happiness","kindness","loneliness",
	"readiness","sadness","sickness","weakness","awareness","business","fairness","fitness",
	"greatness","illness","neatness","politeness","quietness","seriousness","sweetness",
	"thickness","tidiness","usefulness","worthless","comfortable","available","acceptable",
	"adorable","affordable","believable","changeable","comparable","considerable",
	"deliverable","desirable","disposable","enjoyable","fashionable","favorable","flexible",
	"forgettable","honorable","horrible","incredible","independent","inevitable","invisible",
	"knowledgeable","laughable","manageable","memorable","miserable","movable","notable",
	"observable","possible","predictable","preferable","presentable","printable","probable",
	"profitable","questionable","reasonable","reliable","remarkable","removable","respectable",
	"responsible","reversible","sensible","sociable","suitable","terrible","understandable",
	"unforgettable","valuable","visible","washable","workable",
	-- Added everyday, mobile-chat, and Roblox vocabulary (dictionary only).
	"obby","obbies","obbyist","parkour","tycoon","simulator","simulators",
	"roleplay","roleplaying","roleplayer","avatar","avatars","outfit","outfits",
	"accessory","accessories","ugc","limited","trading","trader","tradeable",
	"inventory","backpack","loadout","emote","emotes","animation","animations",
	"screenshot","screenshots","thumbnail","thumbnails","server","servers",
	"private","public","rejoin","respawn","spawnpoint","checkpoint","obby",
	"checkpointed","teleport","teleporting","teleported","teleportation",
	"obby","obbying","obbyist","leaderboard","排行榜",
	"moderator","moderators","admin","admins","administrator","administrators",
	"developer","developers","devforum","studio","studios","luau","datastore",
	"datastores","scriptable","plugin","plugins","workspace","replicatedstorage",
	"startergui","starterplayer","serverstorage","serverscriptservice",
	"remoteevent","remoteevents","remotefunction","remotefunctions",
	"part","parts","mesh","meshes","texture","textures","decal","decals",
	"terrain","rig","rigs","r15","r6","npc","npcs","pathfinding",
	"hitbox","hitboxes","cooldown","cooldowns","quest","quests","mission","missions",
	"badge","badges","achievement","achievements","currency","coins","gems",
	"rebirth","rebirths","upgrade","upgrades","upgrading","unlocked","unlocking",
	"grinding","grind","farming","farmable","crafting","crafted","blueprint",
	"blueprints","resource","resources","minigame","minigames","matchmaking",
	"crossplay","cross-platform","gamepass","gamepasses","developerproduct",
	"developerproducts","premium","robux","blox","bloxburg","brookhaven",
	"adoptme","adoptme","jailbreak","arsenal","bedwars","doors","evade",
	"mm2","murdermystery2","piggy","rainbowfriends","pressure","dressup",
	"speedrun","speedrunning","speedrunner","speedrunners","parkour",
	"mobile","tablet","touchscreen","touchscreened","autocorrect","autocorrection",
	"keyboard","keyboards","typo","typos","misspelling","misspellings",
	"chatbox","chatboxes","textbox","textboxes","message","messages",
	"messaging","replies","replying","conversation","conversations",
	"notification","notifications","settings","setting","profile","profiles",
	"username","usernames","displayname","displaynames","friendlist","friendlists",
	"follower","followers","following","unfollow","unfriended","friendship",
	"laggy","lagging","lagged","latency","ping","fps","framerate",
	"crash","crashed","crashing","freezing","frozen","glitch","glitches",
	"buggy","bugfix","bugfixes","patch","patches","update","updates",
	"updating","download","downloads","install","installed","installing",
	"uninstall","reinstall","restarting","restarted","reconnect","reconnected",
	"connection","disconnect","disconnected","disconnecting","wifi","wi-fi",
	"internet","offline","online","device","devices","performance",
	"smooth","smoother","smoothly","responsive","compatibility","compatible",
	"unavailable","available","automatically","manually","probably","basically",
	"actually","especially","usually","definitely","literally","seriously",
	"obviously","apparently","honestly","fortunately","unfortunately",
	"anyway","anyways","alright","okay","okey","kinda","sorta",
	"someone","somebody","anyone","anybody","everyone","everybody",
	"nothing","something","anything","everything","somewhere","anywhere",
	"everywhere","nowhere","whatever","whenever","wherever","whoever",
	"yourself","yourselves","themselves","ourselves","somehow","maybe",
	"perhaps","instead","although","throughout","meanwhile","otherwise",
	"because","therefore","however","whenever","whether","unless",
	"should've","could've","would've","they've","we've","you've",
	"isn't","aren't","wasn't","weren't","doesn't","didn't","haven't",
	"hasn't","hadn't","wouldn't","couldn't","shouldn't","mustn't",
	"we're","they're","you're","that's","there's","here's","what's",
	"who's","where's","when's","how's","let's","it'll","you'll",
	"they'll","we'll","he'll","she'll","we'd","they'd","you'd",

}

-- ============================================================================
-- BUILD LOOKUP SETS
-- ============================================================================

local DICT_SET = {}
local DICT_RANK = {}
local DICT_LIST = {}
-- Normalize every dictionary entry to lowercase. The input token is lowercase
-- during lookup, so mixed-case entries must be normalized too; otherwise valid
-- words can be mistaken for typos and replaced with a nearby dictionary word.
local function addDictionaryWord(word)
	local lower = tostring(word):lower()
	if lower ~= "" and not DICT_SET[lower] then
		DICT_SET[lower] = true
		DICT_RANK[lower] = #DICT_LIST + 1
		table.insert(DICT_LIST, lower)
	end
end

for _, w in ipairs(DICT) do addDictionaryWord(w) end
for _, w in ipairs(EXTRA_WORDS) do addDictionaryWord(w) end

local NAMES_SET = {}
for _, w in ipairs(NAMES) do
	local lower = w:lower()
	NAMES_SET[lower] = true
	addDictionaryWord(lower)
end

local KEEP = {}
for _, w in ipairs(SLANG_KEEP) do KEEP[w] = true end
for k in pairs(WORDS) do KEEP[k] = true end
for _, pair in ipairs(CONTRACTIONS) do
	KEEP[pair[1]] = true
	KEEP[pair[2]:lower()] = true
end

-- ============================================================================
-- BIGRAMS — context for tie-breaking
-- ============================================================================

local BIGRAMS = {
	["to the"] = 5, ["in the"] = 5, ["of the"] = 5, ["on the"] = 5, ["at the"] = 5,
	["for the"] = 4, ["from the"] = 4, ["with the"] = 4, ["by the"] = 4,
	["i am"] = 5, ["i have"] = 4, ["i will"] = 4, ["i would"] = 4, ["i can"] = 4,
	["i don't"] = 5, ["i'm"] = 5, ["i've"] = 4, ["i'll"] = 4,
	["you are"] = 5, ["you have"] = 4, ["you will"] = 4, ["you can"] = 4,
	["you don't"] = 4, ["you're"] = 5, ["you've"] = 4, ["you'll"] = 4,
	["he is"] = 4, ["she is"] = 4, ["it is"] = 5, ["that is"] = 4, ["there is"] = 4,
	["they are"] = 4, ["we are"] = 4, ["we have"] = 4,
	["do not"] = 4, ["does not"] = 4, ["did not"] = 4, ["can not"] = 4,
	["a lot"] = 5, ["a few"] = 4, ["a little"] = 4, ["a good"] = 4, ["a great"] = 4,
	["the same"] = 4, ["the best"] = 4, ["the first"] = 4, ["the last"] = 4,
	["the most"] = 4, ["the other"] = 4, ["the world"] = 4, ["the way"] = 4,
	["in a"] = 4, ["in my"] = 4, ["in your"] = 4, ["in his"] = 4, ["in her"] = 4,
	["on a"] = 4, ["on my"] = 4, ["on your"] = 4,
	["at a"] = 4, ["at my"] = 4, ["to a"] = 4, ["to be"] = 5,
	["to do"] = 4, ["to get"] = 4, ["to go"] = 4, ["to have"] = 4, ["to make"] = 4,
	["to me"] = 4, ["to you"] = 4, ["to him"] = 4, ["to her"] = 4, ["to us"] = 4,
	["of course"] = 5, ["of my"] = 4, ["of your"] = 4, ["of his"] = 4, ["of her"] = 4,
	["for a"] = 4, ["for me"] = 4, ["for you"] = 4, ["for him"] = 4, ["for her"] = 4,
	["with a"] = 4, ["with my"] = 4, ["with you"] = 4, ["with me"] = 4, ["with him"] = 4,
	["want to"] = 5, ["need to"] = 5, ["going to"] = 5, ["have to"] = 5, ["used to"] = 4,
	["able to"] = 4, ["about to"] = 4, ["back to"] = 4, ["up to"] = 4, ["down to"] = 4,
	["out of"] = 5, ["because of"] = 4, ["instead of"] = 4, ["kind of"] = 4, ["sort of"] = 4,
	["some of"] = 4, ["one of"] = 4, ["all of"] = 4, ["none of"] = 4, ["most of"] = 4,
	["very good"] = 4, ["very well"] = 4, ["very much"] = 4, ["very nice"] = 4,
	["so much"] = 4, ["so many"] = 4, ["too much"] = 4, ["too many"] = 4,
	["thank you"] = 5, ["excuse me"] = 4, ["good morning"] = 4, ["good night"] = 4,
	["how are"] = 4, ["how do"] = 4, ["how much"] = 4, ["how many"] = 4, ["how long"] = 4,
	["what are"] = 4, ["what do"] = 4, ["what is"] = 4, ["what was"] = 4,
	["where are"] = 4, ["where is"] = 4, ["where do"] = 4,
	["when are"] = 4, ["when is"] = 4, ["when do"] = 4,
	["who are"] = 4, ["who is"] = 4, ["who do"] = 4,
	["why are"] = 4, ["why is"] = 4, ["why do"] = 4, ["why not"] = 4,
}

-- ============================================================================
-- HELPERS
-- ============================================================================

local function escapePattern(s)
	return (s:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1"))
end

local sortedContractions = {}
for _, pair in ipairs(CONTRACTIONS) do table.insert(sortedContractions, pair) end
table.sort(sortedContractions, function(a, b) return #a[1] > #b[1] end)

local sortedWords = {}
for k in pairs(WORDS) do table.insert(sortedWords, k) end
table.sort(sortedWords, function(a, b) return #a > #b end)

local sortedPhrases = {}
for k in pairs(PHRASE_FIXES) do table.insert(sortedPhrases, k) end
table.sort(sortedPhrases, function(a, b) return #a > #b end)

local function damerau(a, b)
	local la, lb = #a, #b
	if la == 0 then return lb end
	if lb == 0 then return la end
	if math.abs(la - lb) > 2 then return 99 end

	local start = 1
	while start <= la and start <= lb and a:sub(start, start) == b:sub(start, start) do
		start += 1
	end
	local endA, endB = la, lb
	while endA >= start and endB >= start and a:sub(endA, endA) == b:sub(endB, endB) do
		endA -= 1
		endB -= 1
	end
	local sa = a:sub(start, endA)
	local sb = b:sub(start, endB)
	local n, m = #sa, #sb
	if n == 0 then return m end
	if m == 0 then return n end
	if math.abs(n - m) > 2 then return 99 end

	local d = {}
	for i = 0, n do
		d[i] = {}
		for j = 0, m do d[i][j] = 0 end
		d[i][0] = i
	end
	for j = 0, m do d[0][j] = j end

	for i = 1, n do
		for j = 1, m do
			local cost = (sa:sub(i, i) == sb:sub(j, j)) and 0 or 1
			local best = d[i-1][j] + 1
			local ins = d[i][j-1] + 1
			if ins < best then best = ins end
			local sub = d[i-1][j-1] + cost
			if sub < best then best = sub end
			if i > 1 and j > 1
				and sa:sub(i, i) == sb:sub(j-1, j-1)
				and sa:sub(i-1, i-1) == sb:sub(j, j) then
				local trans = d[i-2][j-2] + 1
				if trans < best then best = trans end
			end
			d[i][j] = best
		end
	end
	return d[n][m]
end

local function bigramScore(prevWord, cand, nextWord)
	local score = 0
	if prevWord and prevWord ~= "" then
		local s = BIGRAMS[prevWord .. " " .. cand]
		if s then score += s end
	end
	if nextWord and nextWord ~= "" then
		local s = BIGRAMS[cand .. " " .. nextWord]
		if s then score += s end
	end
	return score
end

local function shapeScore(token, cand)
	local score = 0
	if token:sub(1, 1):lower() == cand:sub(1, 1):lower() then score += 3 end
	if token:sub(-1):lower() == cand:sub(-1):lower() then score += 2 end
	if #token == #cand then score += 2 end
	local function vowelShape(s)
		return (s:lower():gsub("[^aeiou]", "c"):gsub("[aeiou]", "v")):sub(1, 4)
	end
	if vowelShape(token) == vowelShape(cand) then score += 2 end
	return score
end

-- ============================================================================
-- AUTOCORRECT
-- ============================================================================

local function autocorrectToken(token, prevWord, nextWord)
	local lower = token:lower()
	if #lower <= 2 then return nil end
	if DICT_SET[lower] then return nil end
	if KEEP[lower] then return nil end
	if lower:match("^%d+$") then return nil end
	if lower:match("^[@#/]") then return nil end
	if lower:match("://") then return nil end
	if lower:find("%.") and #lower > 4 then return nil end

	local maxDist = #lower >= 7 and 2 or 1
	local candidates = {}

	for _, w in ipairs(DICT_LIST) do
		if math.abs(#w - #lower) <= maxDist then
			local d = damerau(lower, w)
			if d <= maxDist then
				table.insert(candidates, {word = w, dist = d})
			end
		end
	end

	if #candidates == 0 then return nil end

	-- Avoid guessing when several dictionary words are equally close. Explicit
	-- TYPO_FIX entries still handle known mistakes; fuzzy correction is only
	-- used when there is one unambiguous closest match.
	local minDist = 99
	local closestCount = 0
	for _, c in ipairs(candidates) do
		if c.dist < minDist then
			minDist = c.dist
			closestCount = 1
		elseif c.dist == minDist then
			closestCount += 1
		end
	end
	if closestCount > 1 then return nil end

	local function candScore(c)
		local s = 0
		s -= c.dist * 100
		s -= (DICT_RANK[c.word] or 9999) / 10
		s += bigramScore(prevWord, c.word, nextWord) * 2
		s += shapeScore(lower, c.word)
		return s
	end

	local best = nil
	local bestScore = -math.huge
	for _, c in ipairs(candidates) do
		local s = candScore(c)
		if s > bestScore then
			bestScore = s
			best = c
		end
	end

	if best then
		if token:match("^%u") then
			return best.word:sub(1, 1):upper() .. best.word:sub(2)
		end
		return best.word
	end
	return nil
end

local function autocorrect(text)
	-- 1. Phrase pass first
	text = text:lower()
	for _, phrase in ipairs(sortedPhrases) do
		local pat = "%f[%w]" .. escapePattern(phrase) .. "%f[%W]"
		text = text:gsub(pat, PHRASE_FIXES[phrase])
	end

	-- 2. Per-token autocorrect
	local tokens = {}
	local pos = 1
	while pos <= #text do
		local s, e = text:find("[%a']+", pos)
		if not s then
			table.insert(tokens, {text = text:sub(pos), sep = true})
			break
		end
		if s > pos then
			table.insert(tokens, {text = text:sub(pos, s - 1), sep = true})
		end
		table.insert(tokens, {text = text:sub(s, e)})
		pos = e + 1
	end

	local function prevWord(idx)
		for i = idx - 1, 1, -1 do
			if not tokens[i].sep then return tokens[i].text:lower() end
		end
		return nil
	end
	local function nextWord(idx)
		for i = idx + 1, #tokens do
			if not tokens[i].sep then return tokens[i].text:lower() end
		end
		return nil
	end

	for i, tok in ipairs(tokens) do
		if not tok.sep then
			local fixed = autocorrectToken(tok.text, prevWord(i), nextWord(i))
			if fixed then tok.text = fixed end
		end
	end

	local out = {}
	for _, tok in ipairs(tokens) do
		table.insert(out, tok.text)
	end
	return table.concat(out)
end

-- ============================================================================
-- GRAMMAR / PUNCTUATION
-- ============================================================================

local function isQuestion(text)
	local lower = text:lower()
	if lower:find("%?") then return true end
	for _, w in ipairs(QUESTION_STARTERS) do
		local pat = "^" .. escapePattern(w) .. "%f[%W]"
		if lower:match(pat) then return true end
	end
	return false
end

local function isExclamation(text)
	local lower = text:lower()
	local firstWord = lower:match("^(%w+)")
	if firstWord and table.find(EXCLAIM_WORDS, firstWord) then
		local wordCount = 0
		for _ in lower:gmatch("%S+") do wordCount += 1 end
		if wordCount <= 6 then return true end
	end
	if lower:find("!!") then return true end
	return false
end

local function addCommas(text)
	local result = text
	for _, conj in ipairs(COMMA_CONJUNCTIONS) do
		local pat = "%s+" .. conj .. "%f[%W]"
		local new, count = result:gsub(pat, ", " .. conj, 1)
		if count > 0 then
			local wordCount = 0
			for _ in result:gmatch("%S+") do wordCount += 1 end
			if wordCount >= 8 then result = new end
		end
	end
	result = result:gsub("^Yes%s+(%a)", "Yes, %1")
	result = result:gsub("^No%s+(%a)", "No, %1")
	result = result:gsub("^Well%s+(%a)", "Well, %1")
	result = result:gsub("^Hey%s+(%a)", "Hey, %1")
	result = result:gsub("^Oh%s+(%a)", "Oh, %1")
	result = result:gsub("^OK%s+(%a)", "OK, %1")
	result = result:gsub("^Okay%s+(%a)", "Okay, %1")
	return result
end

local function balanceQuotes(text)
	local _, count = text:gsub('"', "")
	if count % 2 == 1 then text = text .. '"' end
	return text
end

local function addTerminalPunctuation(text)
	local trimmed = text:gsub("%s+$", "")
	if trimmed:match("[%.%!%?]$") then return trimmed end
	if isQuestion(trimmed) then return trimmed .. "?" end
	if isExclamation(trimmed) then return trimmed .. "!" end
	return trimmed .. "."
end

-- ============================================================================
-- MAIN FIX PIPELINE
-- ============================================================================

local function fix(input)
	if #input == 0 then return input end
	local text = input
	text = text:gsub("^%s+", ""):gsub("%s+$", "")
	text = text:gsub("%s+", " ")

	text = autocorrect(text)

	local work = text:lower()

	for _, pair in ipairs(sortedContractions) do
		local pat = "%f[%w]" .. escapePattern(pair[1]) .. "%f[%W]"
		work = work:gsub(pat, pair[2])
	end

	for _, k in ipairs(sortedWords) do
		local pat = "%f[%w]" .. escapePattern(k) .. "%f[%W]"
		work = work:gsub(pat, WORDS[k])
	end

	work = work:gsub("%f[%w]i%f[%W]", "I")

	for _, word in ipairs(PROPER) do
		local pat = "%f[%w]" .. escapePattern(word:lower()) .. "%f[%W]"
		work = work:gsub(pat, word)
	end

	work = work:gsub("^%l", string.upper)
	work = work:gsub("([%.%!%?]%s+)(%l)", function(a, b) return a .. b:upper() end)

	work = work:gsub("%s+([,%.%!%?;:])", "%1")
	work = work:gsub("([,%.%!%?;:])(%a)", "%1 %2")
	work = work:gsub("%.%s*%.%s*%.+", "...")
	work = work:gsub("([!%?])%1+", "%1")
	work = work:gsub(",%s+,", ",")

	work = addCommas(work)
	work = balanceQuotes(work)
	work = addTerminalPunctuation(work)

	work = work:gsub("%s+", " ")
	work = work:gsub("^%s+", ""):gsub("%s+$", "")
	return work
end

-- ============================================================================
-- STATE
-- ============================================================================

local enabled = true
local stats = {
	fixed = 0, skipped = 0,
	sendHooked = false,
	coreBoxesHooked = 0,
	textChangedHits = 0,
}

local TOGGLE_KEY = Enum.KeyCode.RightShift
local CHAT_COMMAND = "grammar"

-- ============================================================================
-- TOAST
-- ============================================================================

local function getToastScreen()
	local s = playerGui:FindFirstChild("GrammarToast")
	if not s then
		s = Instance.new("ScreenGui")
		s.Name = "GrammarToast"
		s.ResetOnSpawn = false
		s.IgnoreGuiInset = true
		s.DisplayOrder = 999
		s.Parent = playerGui
	end
	return s
end

local function toast(message)
	local screen = getToastScreen()
	local old = screen:FindFirstChild("ToastFrame")
	if old then old:Destroy() end

	local frame = Instance.new("Frame")
	frame.Name = "ToastFrame"
	frame.Size = UDim2.new(0, 280, 0, 44)
	frame.Position = UDim2.new(1, -292, 0, 60)
	frame.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
	frame.BackgroundTransparency = 0.1
	frame.BorderSizePixel = 0
	frame.Parent = screen

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = frame

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, -16, 1, -8)
	label.Position = UDim2.new(0, 8, 0, 4)
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.fromRGB(240, 240, 240)
	label.TextSize = 13
	label.Font = Enum.Font.GothamMedium
	label.TextWrapped = true
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Text = message
	label.Parent = frame

	task.delay(2.5, function()
		if frame and frame.Parent then frame:Destroy() end
	end)
end

-- ============================================================================
-- TOGGLE — button, keybind, chat command, programmatic
-- ============================================================================

local function setEnabled(state)
	enabled = state
	local gui = playerGui:FindFirstChild("GrammarToggle")
	if gui then
		local btn = gui:FindFirstChild("ToggleBtn")
		if btn then
			btn.Text = enabled and "✓" or "✕"
			btn.TextColor3 = enabled
				and Color3.fromRGB(0, 220, 120)
				or Color3.fromRGB(220, 80, 80)
			btn.BackgroundColor3 = enabled
				and Color3.fromRGB(40, 40, 48)
				or Color3.fromRGB(60, 40, 40)
		end
	end
	toast(enabled and "Grammar fixer ON" or "Grammar fixer OFF")
end

local function toggleEnabled()
	setEnabled(not enabled)
end

local function buildToggle()
	local existing = playerGui:FindFirstChild("GrammarToggle")
	if existing then existing:Destroy() end

	local screen = Instance.new("ScreenGui")
	screen.Name = "GrammarToggle"
	screen.ResetOnSpawn = false
	screen.IgnoreGuiInset = true
	screen.DisplayOrder = 999
	screen.Parent = playerGui

	local button = Instance.new("TextButton")
	button.Name = "ToggleBtn"
	button.Size = UDim2.new(0, 56, 0, 56)
	button.Position = UDim2.new(0, 12, 1, -120)
	button.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
	button.BorderSizePixel = 0
	button.Text = enabled and "✓" or "✕"
	button.TextColor3 = enabled
		and Color3.fromRGB(0, 220, 120)
		or Color3.fromRGB(220, 80, 80)
	button.TextSize = 28
	button.Font = Enum.Font.GothamBold
	button.AutoButtonColor = true
	button.Parent = screen

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 28)
	corner.Parent = button

	button.Activated:Connect(function()
		toggleEnabled()
	end)

	local dragging = false
	local dragStart, startPos
	button.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = button.Position
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
			or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			button.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + delta.X,
				startPos.Y.Scale, startPos.Y.Offset + delta.Y
			)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)

	UserInputService.TextBoxFocused:Connect(function()
		button.Position = UDim2.new(0, 12, 1, -320)
	end)
	UserInputService.TextBoxFocusReleased:Connect(function()
		button.Position = UDim2.new(0, 12, 1, -120)
	end)
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == TOGGLE_KEY then
		toggleEnabled()
	end
end)

TextChatService.SendingMessage:Connect(function(message)
	local text = message.Text
	if not text or not text:lower():match("^:grammar") then return end

	local arg = text:lower():match("^:grammar%s*(%S*)")
	if arg == "on" then
		setEnabled(true)
	elseif arg == "off" then
		setEnabled(false)
	else
		toggleEnabled()
	end

	pcall(function() message.Text = "" end)
end)

_G.GrammarFixerSet = setEnabled

buildToggle()

-- ============================================================================
-- CHAT HOOKS
-- ============================================================================

local hookedBoxes = setmetatable({}, { __mode = "k" })

local function looksLikeChatBox(box)
	local name = box.Name:lower()
	if name:find("chat") or name:find("input") or name:find("textbox") then
		return true
	end
	local parent = box.Parent
	if parent then
		local pn = parent.Name:lower()
		if pn:find("chat") then return true end
	end
	return false
end

local function hookChatBox(box)
	if hookedBoxes[box] then return end
	hookedBoxes[box] = true
	stats.coreBoxesHooked += 1

	box.FocusLost:Connect(function(enterPressed)
		if not enabled then return end
		if not enterPressed then return end
		local text = box.Text
		if not text or #text == 0 then return end
		local ok, fixed = pcall(fix, text)
		if not ok or fixed == text then return end
		pcall(function() box.Text = fixed end)
	end)

	local lastFix = 0
	pcall(function()
		box:GetPropertyChangedSignal("Text"):Connect(function()
			if not enabled then return end
			if not box:IsFocused() then return end
			local text = box.Text
			if not text or #text == 0 then return end
			local now = os.clock()
			if now - lastFix < 0.25 then return end
			lastFix = now
			stats.textChangedHits += 1
		end)
	end)

	pcall(function()
		box.InputEnded:Connect(function(input)
			if not enabled then return end
			if input.UserInputType ~= Enum.UserInputType.Touch then return end
			local text = box.Text
			if not text or #text == 0 then return end
			local ok, fixed = pcall(fix, text)
			if not ok or fixed == text then return end
			pcall(function() box.Text = fixed end)
		end)
	end)
end

local function scanCoreGui()
	pcall(function()
		for _, desc in ipairs(CoreGui:GetDescendants()) do
			if desc:IsA("TextBox") and looksLikeChatBox(desc) then
				hookChatBox(desc)
			end
		end
	end)
end

local function scanPlayerGui()
	for _, desc in ipairs(playerGui:GetDescendants()) do
		if desc:IsA("TextBox") and looksLikeChatBox(desc) then
			hookChatBox(desc)
		end
	end
end

local function hookSendingMessage()
	local ok, err = pcall(function()
		TextChatService.SendingMessage:Connect(function(message)
			if not enabled then return end
			local text = message.Text
			if not text or #text == 0 then return end
			local ok2, fixed = pcall(fix, text)
			if not ok2 then return end
			if fixed == text then
				stats.skipped += 1
				return
			end
			local setOk = pcall(function()
				message.Text = fixed
			end)
			if setOk then
				stats.fixed += 1
				toast("✏️ " .. fixed)
			end
		end)
	end)
	if ok then
		stats.sendHooked = true
		print("[GrammarFixer] SendingMessage hooked ✓")
	else
		warn("[GrammarFixer] SendingMessage hook failed:", err)
	end
end

hookSendingMessage()
scanCoreGui()
scanPlayerGui()

pcall(function()
	CoreGui.DescendantAdded:Connect(function(desc)
		if desc:IsA("TextBox") and looksLikeChatBox(desc) then
			hookChatBox(desc)
		end
	end)
end)

playerGui.DescendantAdded:Connect(function(desc)
	if desc:IsA("TextBox") and looksLikeChatBox(desc) then
		hookChatBox(desc)
	end
end)

task.spawn(function()
	while true do
		task.wait(2)
		scanCoreGui()
		scanPlayerGui()
	end
end)

-- ============================================================================
-- EXPORTS + DEBUG
-- ============================================================================

_G.GrammarFix = fix
_G.GrammarFixerToggle = toggleEnabled
_G.GrammarFixerDebug = function()
	print("=== GrammarFixer v11 debug ===")
	print("enabled:", enabled)
	print("SendingMessage hooked:", stats.sendHooked)
	print("CoreGui chat boxes hooked:", stats.coreBoxesHooked)
	print("text-change hits:", stats.textChangedHits)
	print("fixed:", stats.fixed, "skipped:", stats.skipped)
	print("dictionary size:", #DICT_LIST)
	print("names:", #NAMES)
	print("slang keep:", #SLANG_KEEP)
	print("phrase fixes:", #sortedPhrases)
	print("toggle key:", TOGGLE_KEY.Name)
	print("chat command:", ":" .. CHAT_COMMAND)
	local ok, err = pcall(function()
		for _, d in ipairs(CoreGui:GetDescendants()) do
			if d:IsA("TextBox") and looksLikeChatBox(d) then
				print("  CoreGui TextBox:", d:GetFullName())
			end
		end
	end)
	if not ok then
		print("CoreGui scan error:", err)
	end
end

return { fix = fix }
