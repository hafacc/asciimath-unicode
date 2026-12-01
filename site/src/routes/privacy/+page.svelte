<!-- @component what the extension, the keyboards and this site do with data -->
<script lang="ts">
    import { copy } from "../../copy.ts";
    import TextPage from "../../text-page.svelte";
</script>

<TextPage
    title="Privacy"
    path="privacy"
    description="What the Ascii Math Unicode Chrome extension, Mac and Windows keyboards, and this site do with your data. Nothing you type leaves your computer, and nothing tracks you."
>
    <p>
        Ascii Math Unicode doesn't collect, keep or share anything about you or
        what you type. There are no accounts, ads, analytics or tracking. All
        conversion happens on your own computer.
    </p>

    <h2>Chrome extension</h2>
    <p>
        The extension only runs on a page after you turn it on there, by
        clicking its icon or pressing its shortcut. On that page it reads what
        you type into text boxes to find math between your markers, and replaces
        that math with unicode. The text never leaves your browser, and the
        extension makes no network requests at all.
    </p>
    <p>
        It keeps your options with Chrome's storage for extensions. If you sign
        in to Chrome with sync turned on, Chrome copies those options to your
        other computers through your Google account, as it does for other
        extensions. If you choose to keep it on for whole sites, it keeps the
        list of those sites on your computer, and Chrome asks you for access to
        each one. While the browser is open it also remembers which tabs it's
        turned on in, and forgets them when Chrome closes.
    </p>

    <h2>Mac keyboard</h2>
    <p>
        While it's the input source you've picked, the keyboard sees the keys
        you type, as every keyboard on a Mac does. It holds only the math you
        type between markers, converts it, and keeps none of it. Its options are
        kept in its preferences on your Mac.
    </p>
    <p>
        It goes online only when you choose Check for updates from the input
        menu. Then it asks GitHub for the newest release. Like any web request,
        this tells GitHub your IP address, along with the keyboard's version and
        your version of macOS. Choosing Download opens the installer's GitHub
        address in your browser. GitHub's handling of these requests is covered
        by the
        <a
            href="https://docs.github.com/site-policy/privacy-policies/github-general-privacy-statement"
            >GitHub privacy statement</a
        >.
    </p>

    <h2>Windows keyboard</h2>
    <p>
        Like the Mac keyboard, it holds only the math you type between markers
        and keeps none of it. Its options are kept in the Windows registry under
        your user account. It never goes online.
    </p>

    <h2>This site</h2>
    <p>
        This site has no cookies, analytics or outside scripts. It's hosted on
        GitHub Pages, which may log visitors' IP addresses, as described in the
        GitHub privacy statement. The downloads are served by GitHub, and Add to
        Chrome leads to the Chrome Web Store.
    </p>

    <h2>Contact</h2>
    <p>
        Questions about privacy go to
        <a href="mailto:{copy.supportEmail}">{copy.supportEmail}</a>.
    </p>

    <p class="text-muted-foreground text-sm">Last updated November 15, 2026.</p>
</TextPage>
