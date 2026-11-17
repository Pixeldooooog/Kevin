import { Radio, ShieldCheck, SlidersHorizontal, Settings, X } from "lucide-solid";
import { For, onMount, onCleanup, type Accessor, type JSX } from "solid-js";

type Props = {
  section: Accessor<string>;
  setSection: (section: string) => void;
  close: () => void;
  children: JSX.Element;
};

/** Native dialog owns modal focus, Escape and background inertness. */
export function SettingsFrame(props: Props) {
  let dialog!: HTMLDialogElement;
  let content!: HTMLDivElement;
  const sections = [
    { id: "model", label: "模型", icon: Radio },
    { id: "permissions", label: "权限与偏好", icon: ShieldCheck },
    { id: "reading", label: "阅读与反馈", icon: SlidersHorizontal },
    { id: "advanced", label: "高级配置", icon: Settings },
  ];
  onMount(() => {
    const trigger = document.activeElement;
    dialog.showModal();
    onCleanup(() => {
      dialog.close();
      if (trigger instanceof HTMLElement && trigger.isConnected) trigger.focus();
    });
  });
  return (
    <dialog ref={dialog} class="settings-dialog" aria-labelledby="settings-title"
      onClose={props.close} onClick={(event) => {
        if (event.target === dialog) props.close();
      }}>
      <div class="settings-frame">
        <header class="settings-header">
          <h1 id="settings-title">设置</h1>
          <button class="icon-button" aria-label="关闭设置" title="关闭设置" onClick={props.close}><X size={20} /></button>
        </header>
        <nav class="settings-navigation" aria-label="设置分类">
          <For each={sections}>{item => (
            <button aria-current={props.section() === item.id ? "page" : undefined}
              onClick={() => { props.setSection(item.id); content.scrollTo(0, 0); }}>
              <item.icon size={18} /><span>{item.label}</span>
            </button>
          )}</For>
        </nav>
        <div ref={content} class="settings-content">{props.children}</div>
      </div>
    </dialog>
  );
}
