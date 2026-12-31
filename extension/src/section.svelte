<!-- @component a titled card of option rows -->
<script lang="ts">
    import type { Snippet } from "svelte";

    interface Props {
        title: string;
        children: Snippet;
    }

    let { title, children }: Props = $props();
</script>

<section class="flex flex-col gap-2.5">
    <h2
        class="text-muted-foreground ml-1 text-[13px] font-medium tracking-[0.08em] uppercase"
    >
        {title}
    </h2>
    <div class="bg-card divide-y rounded-2xl border">{@render children()}</div>
</section>
