"use client";

import { type ComponentPropsWithoutRef, type ReactNode } from "react";

function SidebarRoot({ children, className = "", ...props }: ComponentPropsWithoutRef<"aside">) {
  return (
    <aside data-slot="sidebar" className={className} {...props}>
      {children}
    </aside>
  );
}

function SidebarSection({ children, title }: { children: ReactNode; title?: string }) {
  return (
    <div data-slot="sidebar-section" className="p-3">
      {title && (
        <h2 className="mb-2 px-2 text-xs font-semibold uppercase tracking-wide text-muted-foreground">
          {title}
        </h2>
      )}
      <nav className="flex flex-col gap-1">{children}</nav>
    </div>
  );
}

function SidebarItem({
  children,
  active = false,
  as: Component = "button",
  className = "",
  ...props
}: {
  children: ReactNode;
  active?: boolean;
  as?: "button" | "a";
} & ComponentPropsWithoutRef<"button"> &
  ComponentPropsWithoutRef<"a">) {
  const shared = {
    "data-slot": "sidebar-item",
    "data-active": active,
    className: `rounded-lg px-3 py-2 text-left text-sm transition-colors hover:bg-surface-secondary ${className}`,
    ...props,
  };

  if (Component === "a") {
    return <a {...(shared as ComponentPropsWithoutRef<"a">)}>{children}</a>;
  }
  return <button type="button" {...(shared as ComponentPropsWithoutRef<"button">)}>{children}</button>;
}

export const Sidebar = {
  Root: SidebarRoot,
  Section: SidebarSection,
  Item: SidebarItem,
};
