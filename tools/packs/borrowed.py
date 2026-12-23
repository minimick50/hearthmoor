"""Things that Snibs and the badly buried carry about: a toasting fork, a bedpost and a warming pan."""
def items(F, g):
    L = g["LONG"]
    def toasting_fork(m, c, d):
        m.cyl((0, 0, -.42), .028, .024, .24, d, 7, base=True); m.ring((0, 0, -.45), .030, .008, c, 8, 4, (90, 0, 0)); m.cyl((0, 0, -.18), .013, .013, .52, c, 6, base=True, tex="metal")
        for z in (-.02, .05): m.ring((0, 0, z), .020, .007, c, 8, 4)
        m.box((0, 0, .345), (.150, .020, .022), c, tex="metal")
        for x in (-.066, 0, .066): m.cyl((x, 0, .345), .010, .001, .24, c, 5, base=True, tex="metal")
    F["toasting_fork"] = (toasting_fork, L)
    def bedpost(m, c, d):
        m.lathe([(.024, -.40), (.030, -.36), (.026, -.20), (.034, -.14), (.050, -.10), (.034, -.05), (.040, .10), (.058, .26), (.066, .34), (.044, .40), (.060, .44), (.056, .50), (.030, .52)], d, 9, tex="grain")
        m.ball((0, 0, .585), .078, c, sub=2, tex="metal"); m.cyl((0, 0, .505), .040, .048, .03, c, 9, base=True, tex="metal"); m.box((0, -.052, .20), (.030, .030, .10), "#4a2c18")
    F["bedpost"] = (bedpost, L)
    def warming_pan(m, c, d):
        W = [(.0, .030), (.12, .036), (.21, .018), (.245, -.004), (.240, -.030), (.17, -.050), (.0, -.056)]
        m.lathe([(r, z) for r, z in W], c, 16, rot=(90, 0, 0), tex="metal"); m.ring((0, 0, 0), .240, .012, c, 16, 4, (90, 0, 0), tex="metal")
        import math
        for k in range(8): a = math.tau*k/8; m.ball((math.cos(a)*.15, -.040, math.sin(a)*.15), .014, "#2a1c16", (1, .5, 1), 0)
        for k in range(5): a = math.tau*k/5; m.ball((math.cos(a)*.065, -.045, math.sin(a)*.065), .012, "#2a1c16", (1, .5, 1), 0)
        m.cyl((0, 0, -.62), .022, .020, .40, d, 7, base=True, tex="grain"); m.ring((0, 0, -.63), .026, .008, c, 8, 4, (90, 0, 0))
    F["warming_pan"] = (warming_pan, F["shield"][1])
