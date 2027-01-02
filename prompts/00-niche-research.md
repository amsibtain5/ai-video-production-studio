# YouTube Outlier Research (niche research prompt)

Run this once before choosing a niche, and again whenever new topics are needed. Fill in every `[FILL IN]` first; the limits below are defaults to adjust per channel.

## Objective

Use **vidIQ** as the primary research tool to identify 10 high-performing, outlier YouTube videos published within the last 6 months.

Focus on videos from relatively small YouTube channels (fewer than 50,000 subscribers) in this niche: **[FILL IN: niche in one sentence]**.

The goal is to discover proven content opportunities where relatively small creators achieve disproportionately high views through compelling topics, curiosity-driven storytelling, and strong audience interest.

## 1. Research Criteria

Apply the following strict filters:

- **Publication date:** Within the last 6 months from the execution date.
- **Channel size:** Fewer than 50,000 subscribers at the time of research, where historical subscriber data is available.
- **Video performance:** Videos must demonstrate significant outlier performance relative to the publishing channel's normal viewership.
- **Content category:** Educational, documentary-style, explanatory, or investigative content.
- **Research tool:** Use vidIQ for discovery, performance analysis, and validation wherever possible.

### Preferred Content Themes

Prioritize videos about:

1. [FILL IN: theme]
2. [FILL IN: theme]
3. [FILL IN: theme]
4. [FILL IN: theme]
5. [FILL IN: theme]

Examples of interesting subject areas: [FILL IN: 3 to 8 examples]

These are examples, not mandatory topics. Discover actual outlier videos rather than limiting research to them.

## 2. Outlier Identification

Do not classify a video as an outlier simply because it has high views.

Evaluate its performance against the channel's typical performance.

Calculate:

**View Multiplier = Video Views / Channel Typical Views**

Where possible:

- Use the median views of the channel's last 10 comparable long-form videos published before the target video.
- Exclude Shorts, livestreams, and obvious exceptional videos from the baseline.
- If 10 comparable videos are unavailable, use the available sample and clearly disclose the sample size.
- Never substitute an arbitrary industry average for the channel's actual performance.

Prioritize videos with a view multiplier of 5x or higher.

Prefer exceptionally strong outliers (10x+) when sufficient examples are available.

## 3. Required Research Output

Identify the 10 strongest qualifying outlier videos.

For each video, collect:

| Field | Description |
|---|---|
| Rank | Outlier ranking |
| Video Title | Exact published YouTube title |
| Channel Name | Publishing channel |
| Channel Subscribers | Current subscriber count, with observation date |
| Video URL | Direct YouTube URL |
| Publication Date | Original publication date |
| Video Views | Current observed view count |
| Typical Channel Views | Calculated channel baseline |
| View Multiplier | Actual calculated multiplier |
| Video Duration | Total video length |
| Core Hook | The central curiosity or question that attracts viewers |
| Content Angle | The specific subject or mechanism being explained |
| Thumbnail Strategy | Brief description of the visual approach |
| Opening Hook | How the video establishes curiosity in its opening |
| Why It Worked | Evidence-based explanation of its potential appeal |

## 4. Core Hook Analysis

For every selected video, identify the underlying psychological and storytelling mechanism.

Analyze:

- **Curiosity Gap:** What does the viewer want to understand?
- **Relevance:** How familiar is the subject to the target audience?
- **Unexpected Discovery:** What surprising or counterintuitive information is promised?
- **Scale and Complexity:** Does the video reveal something much bigger than viewers initially expect?
- **Visual Potential:** Can the subject be explained through compelling visuals, animations, diagrams, or cinematic footage?
- **Emotional Trigger:** Does it generate surprise, fascination, disbelief, or a desire to understand?

Write the core hook in one concise sentence.

Do not simply repeat the video title. Explain why someone would feel compelled to click.

## 5. Cross-Video Pattern Analysis

After researching all 10 videos, identify common patterns.

Analyze:

1. Which topics consistently generate the strongest outlier performance?
2. Which curiosity-driven title structures appear most frequently?
3. Which kinds of subject attract the most attention?
4. What are viewers most attracted to in this niche (for example surprise, scale, usefulness or story)?
5. What thumbnail patterns appear across successful videos?
6. Which storytelling approaches appear particularly effective?
7. Are there underserved subjects with strong potential for future content?

Distinguish observed evidence from hypotheses. Do not present assumptions as proven YouTube algorithm insights.

## 6. Opportunity Identification for Our AI Video Studio

Use the research findings to generate 10 original video opportunities.

Each opportunity must:

- Be inspired by validated audience interests, not copied from existing videos.
- Fit the channel's niche.
- Have a strong curiosity-driven premise.
- Suit the channel's format (faceless or presenter: [FILL IN]).
- Offer sufficient visual storytelling opportunities using AI-generated footage, animation, stock footage, and motion graphics.
- Have potential for a compelling video of the channel's usual length ([FILL IN]).
- Avoid relying on expensive real-world filming or exclusive footage.

For each opportunity, provide:

| Field | Description |
|---|---|
| Proposed Title | Compelling, clickable YouTube title |
| Central Question | What mystery will the video answer? |
| Core Hook | Why viewers would click |
| Unique Angle | What makes this treatment different? |
| Visual Potential | Suggested visual storytelling approach |
| Reference Outliers | Relevant videos from the research |
| Production Complexity | Low, Medium, or High |
| Opportunity Score | Score out of 10 with justification |

## 7. Research Integrity and Validation

Follow these rules throughout the research:

- Never invent video titles, subscriber counts, view counts, publication dates, or performance multipliers.
- Use actual vidIQ data wherever accessible.
- Cross-check video information against publicly available YouTube data when possible.
- Record the research execution date.
- Distinguish current subscriber counts from historical subscriber counts.
- Clearly identify estimated or unavailable metrics.
- Do not claim a video is an outlier without a calculated baseline.
- Exclude Shorts and livestreams from the primary results.
- Exclude channels with 50,000 or more subscribers.
- If fewer than 10 videos satisfy the criteria, report the actual number found rather than weakening the filters.
- If vidIQ access or any required feature is unavailable, explain the limitation and use an alternative verification method. Never pretend to have accessed data that was unavailable.

## 8. Final Deliverables

Save the research results in the following structure:

`research/outlier-research/`

Create:

1. `01-outlier-videos.md` — Detailed research on the 10 qualifying videos.
2. `02-pattern-analysis.md` — Cross-video analysis and recurring success patterns.
3. `03-video-opportunities.md` — 10 original video opportunities for our channel.
4. `04-research-sources.md` — Source URLs, research date, validation notes, and data limitations.

Create the directory if it does not already exist.

Do not overwrite existing research files without first inspecting and preserving their contents.

## 9. Execution Instructions

Before starting:

1. Inspect the existing AI Video Studio repository structure.
2. Read the relevant project instructions, including `AGENTS.md`, `CLAUDE.md`, and applicable research documentation, if present.
3. Identify existing vidIQ access, integrations, browser tools, and installed research skills.
4. Reuse existing tools and installations wherever possible.
5. Do not install duplicate tools or unnecessary dependencies.
6. Follow the repository's existing naming conventions and documentation standards.

Execute the research systematically and produce all four Markdown deliverables.

**Final objective:** Identify evidence-backed content patterns that explain why small YouTube channels can achieve disproportionately high views, then translate those findings into original, production-ready opportunities for our AI Video Studio.
