"""Makes what is written sound the way that people talk: "It's not here", and not "It is not here". tools/words.py uses it on everything that is said or shown.
Some people do talk like that, and what they say is in tools/formal.txt, one text to a line. Running it again changes nothing."""
import os, re
FORMAL = set(l.rstrip("\n") for l in open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "formal.txt")))
# What has been done, after "have" and "has". Anything else is something that somebody owns.
DONE = r"(?:been|already|got|found|run|left|lost|made|done|seen|come|gone|put|taken|given|finished|beaten|never|just|read|sent|had|set|kept|told|heard|sat|built|caught|won|grown|bought|thrown|drawn|fallen|forgotten|begun|become|worn|woken|(?!need\b|seed\b|bed\b|red\b|feed\b|speed\b|deed\b|weed\b)[a-z]{2,}ed)\b"
NEXT = r"(?= (?!not\b|was\b|were\b|has\b)[a-z%\"'])"                # there has to be a word after it, and one that is not being shouted
NOTS = [("do", "don't"), ("does", "doesn't"), ("did", "didn't"), ("is", "isn't"), ("are", "aren't"), ("was", "wasn't"), ("were", "weren't"), ("has", "hasn't"), ("have", "haven't"), ("had", "hadn't"), ("will", "won't"), ("would", "wouldn't"),
    ("could", "couldn't"), ("should", "shouldn't"), ("must", "mustn't"), ("need", "needn't")]
def like(new, old): return new[0].upper() + new[1:] if old[:1].isupper() else new
# After one of these the verb is the end of the thought: "what it is", "as deep as it is wide", "wherever you are".
GAP = re.compile(r"\b(?:what|where|how|who|whatever|wherever|whoever|whichever|as|than|which|when|why)\b(?: [\w'-]+){0,2} ?$", re.I)
# "The dust on it is thick": there it is not the "it" that is anything.
OFF = re.compile(r"\b(?:of|on|in|to|with|for|at|from|by|under|behind|inside|round|about|near|down|up|out|over|like|through|beside|above|below|in) $", re.I)
def free(m):
    before = re.split(r"[.,;:!?/]", m.string[:m.start()])[-1]
    return not GAP.search(before) and not OFF.search(before)
def rule(pattern, new): return (re.compile(pattern), new)
R = [rule(r"\b(I) am not\b(?! [A-Z]{2})", lambda m: "I'm not"), rule(r"\b(You|you|We|we|They|they) are not\b(?! [A-Z]{2})", lambda m: m.group(1) + "'re not"),
    rule(r"\b([Cc])an ?not\b", lambda m: m.group(1) + "an't"), rule(r"\b(I|We|He|She|They) will not(?=[.!])", lambda m: m.group(0)[:-9] + " will  not")]
R += [rule(r"\b(%s|%s) not\b(?! only\b| [A-Z]{2})" % (a, a.capitalize()), lambda m, b=b: like(b, m.group(1))) for a, b in NOTS]
R += [rule(r"\bI am" + NEXT, lambda m: "I'm" if free(m) else m.group(0)),
    rule(r"\b(It|it|He|he|She|she|That|that|There|there|Here) is" + NEXT, lambda m: m.group(1) + "'s" if free(m) else m.group(0)),
    rule(r"\b(You|you|We|we|They|they) are" + NEXT, lambda m: m.group(1) + "'re" if free(m) else m.group(0)),
    rule(r"\b(I|You|you|We|we|They|they) have (?=" + DONE + ")", lambda m: m.group(1) + "'ve "),
    rule(r"\b(It|it|He|he|She|she|There|there|That) has (?=" + DONE + ")", lambda m: m.group(1) + "'s " if free(m) else m.group(0)),
    rule(r"\b(I|It|it|He|he|She|she|You|you|We|we|They|they|That|There|there) will" + NEXT, lambda m: m.group(1) + "'ll" if free(m) else m.group(0)),
    rule(r"\b(I|He|he|She|she|You|you|We|we|They|they) would" + NEXT, lambda m: m.group(1) + "'d" if free(m) else m.group(0))]
# "He says that he's here", "the best one that you've ever seen": nobody says the "that".
KEEP = {"writes", "wrote", "after", "under", "before", "behind", "over", "near", "beside", "beyond", "inside", "it", "since", "without", "so", "now", "and", "but", "or", "is", "was", "are", "not", "in", "except", "given", "provided", "such", "that", "it's", "that's", "isn't", "wasn't", "just", "only", "than", "as", "all", "of", "about", "at", "with", "for", "on", "by", "to", "from", "if", "when", "like", "just", "tell", "what", "even", "this", "do", "doing", "has"}
TOLD = r"(?:say|says|said|think|thinks|thought|know|knows|knew|believe|suppose|hope|hopes|sure|turns out|afraid|told (?:me|you|him|her|us|them|people)|tell (?:him|her|them|people)|find|found|feel|remember|remembers|heard|bet|swear|swears|notice|decided|decide|wish)"
def loose(m): return m.group(0) if m.group(1).lower() in KEEP or m.group(1).endswith(("'s", "s'")) else m.group(1) + " " + m.group(2)
THAT = [rule(r"([\w%']+) that ((?:I|you|he|she|it|we|they)(?:'\w+)?)(?= [a-z])", loose), rule(r"\b(" + TOLD + r") that (?=(?:nobody|somebody|everybody|everything|nothing|there|there's|the|a|an|my|your|his|her|our|their|this|these|those|people|%s)\b)", lambda m: m.group(1) + " ")]
def spoken(t):
    if t in FORMAL or " " not in t: return t
    for r, f in R + THAT: t = r.sub(f, t)
    return t.replace(" will  not", " will not")
if __name__ == "__main__":
    for a, b in (("It is not what it is.", "It isn't what it is."), ("You are not on the list, and you have a hat.", "You're not on the list, and you have a hat."), ("You are NOT on the LIST.", "You are NOT on the LIST."), ("It looks cheerful. It is not.", "It looks cheerful. It isn't."),
        ("Wherever it is now, it has been there before.", "Wherever it is now, it's been there before."), ("You have only one mouth. You have finished.", "You have only one mouth. You've finished."), ("I will not.", "I will not."), ("That is how good it is at it.", "That's how good it is at it.")):
        assert spoken(a) == b, (spoken(a), b)
        assert spoken(b) == b, b
    print("right")
