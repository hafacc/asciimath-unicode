<!-- @component one toggle of a toggle group -->
<script lang="ts">
    import { ToggleGroup as ToggleGroupPrimitive } from "bits-ui";
    import { cn } from "./utils.ts";

    type Props = ToggleGroupPrimitive.ItemProps;

    let { class: className, ...rest }: Props = $props();
</script>

<ToggleGroupPrimitive.Item
    data-slot="toggle-group-item"
    class={cn(
        "border-input hover:bg-accent focus-visible:ring-ring/50 data-[state=on]:border-primary data-[state=on]:bg-primary data-[state=on]:text-primary-foreground inline-flex items-center justify-center border transition-colors outline-none focus-visible:ring-[3px]",
        className,
    )}
    {...rest}
/>
