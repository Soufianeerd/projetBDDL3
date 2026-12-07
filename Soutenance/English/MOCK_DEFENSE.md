# Progressive Mock Defense Training Plan (French-Speaking Student)

A structured 4-stage rehearsal program to deliver a confident, fluent **18-minute English defense** (including live demos) and handle jury Q&A smoothly.

---

## Stage 1 — Vocabulary & Pronunciation Warm-Up (Day 1, ~30 min)

1. Read `TECHNICAL_VOCABULARY.md` aloud once, paying special attention to:
   - Silent letters and vowels: *height* (`/haɪt/`), *leaf / leaves*, *key*, *query* (`/ˈkwɪəri/`), *foreign* (`/ˈfɒrɪn/`), *hierarchy* (`/ˈhaɪərɑːrki/`).
   - Stress placement: *in-TER-nal*, *REK-ord* (noun), *re-CORD* (verb), *par-TI-al*, *de-TER-mi-nant*, *con-fi-den-ti-AL-i-ty*.
   - False friends check: say **currently** (not *actually*), **sensitive** (not *sensible*), **load** (not *charge*), **data / information** (never plural).
2. Read the **key verified numbers** aloud in English until automatic:
   - *"Thirty-nine thousand, one hundred and ninety-two records"* (`39,192`)
   - *"Thirty-five thousand and seven distinct INSEE keys"* (`35,007`)
   - *"Seventeen thousand, five hundred pages"* (`17,500`)
   - *"Fifty point zero one percent"* (`50.01%`)
   - *"Two point four six microseconds versus one thousand, six hundred and sixty-eight point five seven microseconds"* (`2.46 µs` vs `1,668.57 µs`)
   - *"Sixteen entities, twenty-six relationships, twenty-two business relations, twenty-three physical tables, twenty-one tests, seven SQL queries."*

---

## Stage 2 — Chunked Slide Rehearsal (Day 2, ~45 min)

Practice in three focused blocks with `Soutenance/presentation.pdf` open full-screen:
- **Block A (Slides 1–6, target 6 min 15 s):** Introduction + Dataset + B-tree properties, search, duplicate keys, insertion & split.
- **Block B (Slides 7–8, target 3 min 35 s):** Live Python Demo (`demo.py` + 10 tests) + Performance Analysis (RAM vs disk).
- **Block C (Slides 9–14, target 8 min 10 s):** CSE rules + E/R + Normalization + PostgreSQL + Live PostgreSQL Demo (`run_all_pg14.sh`) + Conclusion.

**Rule for Stage 2:** Do NOT memorize word-for-word like a robot. Memorize the **transition sentence** at the end of each slide and the **3 bullet ideas** per slide.

---

## Stage 3 — Full Timed Dress Rehearsal with Live Demos (Day 3, 2 × 20 min)

Set a stopwatch on your desk and run the entire 18-minute presentation **standing up or sitting as in the exam room**, switching between Slides and Terminal:

| Checkpoint | Target Time | If Late (> +45 s) | If Early (< -45 s) |
|---|---:|---|---|
| End of Slide 3 (Dataset) | **2:35** | Shorten Nancy/Metz details | Mention `14371` having 22 rows |
| End of Slide 6 (Splitting) | **6:15** | Summarize `inserer` in 1 sentence | Walk through `milieu + 1` on `enfants` |
| End of Slide 7 (Python Demo) | **8:30** | Run `demo.py` only, summarize `unittest` | Point to `Height=9, Pages=17500` explicitly |
| End of Slide 8 (Performance) | **9:50** | Keep RAM vs disk to 2 sentences | Contrast `n=4` (`2.28 µs`) vs `n=32` (`4.10 µs`) |
| End of Slide 11 (Normalization) | **13:35** | State BCNF definition + 18/3/1 split | Give the `Poste -> Mandat -> CSE` example |
| End of Slide 13 (PG Demo) | **17:10** | Jump straight to `T-DB19..T-DB21` + `21/21` | Highlight `NCY-2022-PR-01` cascade offer |
| End of Slide 14 (Conclusion) | **18:00** | Keep limitations to 2 bullets | Invite jury questions calmly |

---

## Stage 4 — Simulated Jury Q&A Rounds (Day 4, ~30 min)

Simulate a **10-minute Q&A** by drawing 2 random questions from each category in `SHORT_ANSWERS.md` and answering aloud in **under 30 seconds per question**:

### Mock Round 1 (Core Technical)
1. Why does `_diviser_page` slice `enfants` at `milieu + 1`? *(Target: 20 s)*
2. Why is your fill factor 50.01% instead of 69%? *(Target: 20 s)*
3. Why is `HistoriqueGrade` separated from `Personne`? *(Target: 20 s)*
4. What is the exact definition of BCNF? *(Target: 15 s)*
5. How do you stop a candidate from reading another candidate's reports? *(Target: 25 s)*

### Mock Round 2 (Challenging Follow-Ups)
1. Why is lookup slower at `n = 32` if higher order reduces tree height? *(Target: 25 s)*
2. How would you implement B-tree deletion? *(Target: 30 s)*
3. Why are `Mandat`, `Qualification`, and `Reunion` not strictly BCNF? *(Target: 25 s)*
4. How is the 12-member restricted `PR` panel modeled and enforced? *(Target: 25 s)*
5. What was your personal contribution versus AI assistance? *(Target: 25 s)*

---

## Self-Evaluation Rubric (Check All 10 Before Defense Day)

- [ ] Total duration stays between **17:15 and 18:15** including both live demos.
- [ ] Every slide transition is spoken cleanly without saying *"uh, next slide"*.
- [ ] Both live demos run smoothly with large readable terminal font.
- [ ] Backup files (`results_demo.txt`, `resultats_tests.txt`, `resultats_requetes.txt`) are verified and ready.
- [ ] All 12 mandatory consistency numbers (`39,192`, `35,007`, `n=2`, `17,500`, `h=9`, `10` Python tests, `16` entities, `26` relationships, `22` relations, `23` tables, `21` PG tests, `7` queries) are stated accurately.
- [ ] Experimental results (RAM, sorted CSV 50.01%) are clearly separated from theoretical properties (disk I/O, random-order ~69%).
- [ ] BCNF is stated with **superkey** (not just candidate key).
- [ ] Part II data are explicitly called **fictitious test data**.
- [ ] Zero references to course PDFs or slide numbers during the presentation.
- [ ] Personal contribution and AI transparency statement is delivered clearly and honestly.
