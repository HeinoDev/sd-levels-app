import { mount } from 'svelte';
import App from './App.svelte';
import './style.css';

const devMode = !window.invokeNative;

function render() {
    mount(App, { target: document.getElementById('app') });
}

if (window.name === '' || devMode) {
    if (devMode) {
        document.documentElement.style.visibility = 'visible';
        document.body.style.visibility = 'visible';
        render();
    } else {
        window.addEventListener('message', (event) => {
            if (event.data === 'componentsLoaded') render();
        });
    }
}
