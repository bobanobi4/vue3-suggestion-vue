import { Component } from 'vue';

export interface InputOptions {
    id?: string;
    maxlength?: number;
    type?: string;
    placeholder?: string;
    styleClasses?: string | string[] | Record<string, boolean>;
    wrapperStyleClasses?: string | string[] | Record<string, boolean>;
}
export interface SuggestionOptions {
    listStyleClasses?: string | string[] | Record<string, boolean>;
    groupStyleClasses?: string | string[] | Record<string, boolean>;
    groupHeaderStyleClasses?: string | string[] | Record<string, boolean>;
    itemWrapperStyleClasses?: string | string[] | Record<string, boolean>;
    itemStyleClasses?: string | string[] | Record<string, boolean>;
}
export interface SuggestionItem {
    suggestionGroup?: string;
    [key: string]: any;
}
export interface NormalizedItem extends SuggestionItem {
    vsItemIndex: number;
}
export interface ItemGroup {
    header: string;
    items: NormalizedItem[];
}
export interface GlobalOptions {
    itemTemplate?: Component | null;
    minLen?: number;
    setLabel?: (item: SuggestionItem) => string;
    items?: SuggestionItem[];
    disabled?: boolean;
    loading?: boolean;
    styleClasses?: string | string[] | Record<string, boolean>;
    inputOptions?: InputOptions;
    suggestionOptions?: SuggestionOptions;
}
