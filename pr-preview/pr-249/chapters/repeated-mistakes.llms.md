# Preventing Repeated Mistakes

Code

Published

Last modified: 2026-12-26 00:02:32 (PST)

# 1 Questions to ask after a mistake

When you fix a mistake, you usually fix one copy of it, in the place where someone noticed it. The same mistake can come back in another file, in another form, or after a check has quietly stopped working. [Several independent layers of defense](../chapters/coding-practices.llms.md#sec-defense-in-depth) help, but the number of layers is only one property of a defense. After you fix a mistake, ask:

- **Depth**: if one defense fails, what catches the mistake next?
- **Breadth**: where else could the same mistake happen? Look in the other files, repositories, and projects that share the pattern.
- **Height**: is there a more general rule, or a design in which the mistake cannot be made?
- **Durability**: how will you find out that a defense has stopped working?
- **Response**: when a mistake gets through, who finds out, how fast, and what changes afterward?
- **Dissemination**: does everyone who could make the mistake see the rule when it matters? Keep the rule in one place that every project reads, so that no copy goes out of date.

For example, one group keeps several websites of course notes, where a definition sometimes moves from one page to another. A link that names the page, such as `big-ideas.qmd#def-risk`, breaks when the definition moves. A link that names only the definition, such as `#def-risk`, survives the move on a site that looks up the page when it is built. One of the sites adopted the second form as a rule and added an automated check for it. That defense had depth but no breadth: [the rule and its check were in one repository](https://github.com/Morrison-Lab/ai-config/issues/7498), and another site went on adding links that name the page. The repair added [the check to the set that all the sites share](https://github.com/Morrison-Lab/gha/pull/2936).

# 2 Prefer the defense that needs the least attention

Workplace safety ranks its defenses in a [hierarchy of controls](https://www.cdc.gov/niosh/hierarchy-of-controls/about/index.html): eliminate the hazard, substitute something safer, isolate people from it, change how they work, and, last, give them protective equipment. The first three are preferred because they work without much human effort.

Software has a similar order:

1.  Make the mistake impossible, such as by computing a number in the text from the data instead of typing it.
2.  Block it automatically, such as with a check that fails the pull request.
3.  Ask people to avoid it, such as with a written rule or a review checklist.

A written rule still matters, because it explains what the check enforces and covers what no check can see.

# 3 Keep testing the defenses

[Test each defense when you add it](../chapters/coding-practices.llms.md#sec-defense-in-depth), and then keep testing it. Basiri et al. ([2016](#ref-basiri2016chaos)) describe chaos engineering, which tests a running system by making parts of it fail on purpose. They recommend automating those experiments, because confidence in an old result fades as the system changes. The same applies to a check: keep an example of each mistake it was written to catch, and run the check on those examples on a schedule.

# 4 Plan the response

Chuang et al. ([2020](#ref-chuang2020measurement)) assess how well hospital emergency departments cope with surprises. They rate four abilities, which one of the authors, Erik Hollnagel, had proposed earlier: responding to what happens, monitoring for changes, learning from experience, and anticipating what could come next. Applied to a mistake in research code, they suggest these steps:

- **Respond**: correct the mistake and whatever it affected, and tell the people who used the result.
- **Monitor**: watch for signs that something has changed, such as a check that suddenly reports nothing.
- **Learn**: ask why each defense missed the mistake, and fix the defenses too.
- **Anticipate**: ask what similar mistake the defenses would miss next.

# 5 Design each defense well

Saltzer and Schroeder ([1975](#ref-saltzer1975protection)) list design principles for protecting the information in computers. Four of them carry over to a check on code or prose:

- **Economy of mechanism**: keep the check small and simple, so that a reader can see whether it works.
- **Fail-safe defaults**: they advise refusing access unless a rule permits it. For a check, that means failing when it cannot decide, instead of passing.
- **Complete mediation**: send every change through the check, no matter who makes it or how it arrives.
- **Psychological acceptability**: make the check take little effort to run and its message plain, so that people apply it correctly as a matter of routine.

Back to top

## References

Basiri, Ali, Niosha Behnam, Ruud de Rooij, et al. 2016. “Chaos Engineering.” *IEEE Software* 33 (3): 35–41. <https://doi.org/10.1109/MS.2016.60>.

Chuang, Sheuwen, Ju-Chi Ou, Erik Hollnagel, and Sen-Kuang Hou. 2020. “Measurement of Resilience Potential - Development of a Resilience Assessment Grid for Emergency Departments.” *PLOS ONE* 15 (9): e0239472. <https://doi.org/10.1371/journal.pone.0239472>.

Saltzer, Jerome H., and Michael D. Schroeder. 1975. “The Protection of Information in Computer Systems.” *Proceedings of the IEEE* 63 (9): 1278–308. <https://doi.org/10.1109/PROC.1975.9939>.
