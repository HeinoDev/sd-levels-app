<script>
    import { onMount } from 'svelte';

    let skills = $state(null);

    const totalLevel = $derived((skills ?? []).reduce((sum, s) => sum + s.level, 0));
    const totalXp = $derived((skills ?? []).reduce((sum, s) => sum + s.xp, 0));

    const mock = {
        COOKING: { name: 'COOKING', description: 'Prepare meals and master culinary techniques', xp: 620, level: 4, progress: 48 },
        HACKING: { name: 'HACKING', description: 'Bypass security systems and crack codes', xp: 4070, level: 10, progress: 100 },
        MEDICINE: { name: 'MEDICINE', description: 'Treat injuries and administer medical care', xp: 0, level: 1, progress: 0 },
    };

    function setLevels(levels) {
        if (!levels) return;
        skills = Object.values(levels).sort((a, b) => b.level - a.level || b.xp - a.xp || a.name.localeCompare(b.name));
    }

    function title(name) {
        return name.charAt(0) + name.slice(1).toLowerCase().replaceAll('_', ' ');
    }

    function applyTheme(settings) {
        const theme = settings?.display?.theme ?? settings?.theme;
        if (theme === 'light' || theme === 'dark') document.body.dataset.theme = theme;
    }

    onMount(() => {
        window.useNuiEvent?.('levels', setLevels);
        if (window.fetchNui) {
            Promise.resolve(window.fetchNui('getLevels')).then((levels) => setLevels(levels ?? (skills ? null : {})));
        } else {
            setLevels(mock);
        }
        if (window.GetSettings) {
            Promise.resolve(window.GetSettings()).then(applyTheme).catch(() => {});
        } else {
            applyTheme({ theme: window.matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light' });
        }
        window.OnSettingsChange?.(applyTheme);
    });
</script>

<main class="app">
    <header>
        <h1>Skills</h1>
    </header>

    <div class="scroll">
        {#if skills === null}
            <p class="empty">Loading...</p>
        {:else if skills.length === 0}
            <p class="empty">No skills available.</p>
        {:else}
            <section class="card summary">
                <div><strong>{totalLevel}</strong><span>Total level</span></div>
                <div><strong>{totalXp.toLocaleString()}</strong><span>Total XP</span></div>
                <div><strong>{skills.length}</strong><span>Skills</span></div>
            </section>

            <h2>Your skills</h2>
            <ul class="list">
                {#each skills as skill (skill.name)}
                    {@const maxed = skill.progress >= 100}
                    <li class:maxed>
                        <div class="line">
                            <h3>{title(skill.name)}</h3>
                            <span class="level">Level {skill.level}</span>
                        </div>
                        <p>{skill.description}</p>
                        <div class="bar"><div style:width="{Math.min(100, Math.max(0, skill.progress))}%"></div></div>
                        <div class="line meta">
                            <span>{skill.xp.toLocaleString()} XP</span>
                            <span>{maxed ? 'Max level' : `${Math.floor(skill.progress)}% complete`}</span>
                        </div>
                    </li>
                {/each}
            </ul>
        {/if}
    </div>
</main>
