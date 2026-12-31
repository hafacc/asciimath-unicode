<!-- @component a looping animation of math being typed -->
<script lang="ts">
    import { prefersReducedMotion } from "svelte/motion";
    import type { Frame } from "./demo-frames.ts";

    interface Props {
        /** the moments to show in turn, starting over after the last */
        frames: Frame[];
    }

    let { frames }: Props = $props();

    const keyDelay = 110;
    const restDelay = 2600;
    const still = $derived(prefersReducedMotion.current);

    let index = $state(0);
    const last = $derived(frames.length - 1);
    const frame = $derived(frames[still ? last : index]);

    $effect(() => {
        const timer = still
            ? undefined
            : setTimeout(
                  () => {
                      index = index === last ? 0 : index + 1;
                  },
                  index === last ? restDelay : keyDelay,
              );
        return () => clearTimeout(timer);
    });
</script>

<div
    aria-hidden="true"
    class="bg-accent min-h-30 rounded-xl px-4 py-5 font-mono text-[17px] leading-relaxed break-all whitespace-pre-wrap"
>
    {frame?.plain}<span
        class="decoration-primary underline decoration-2 underline-offset-[6px]"
        >{frame?.held}</span
    ><span
        class="bg-primary ml-px inline-block h-[1.1em] w-0.5 align-text-bottom motion-safe:animate-pulse"
    ></span>
</div>
