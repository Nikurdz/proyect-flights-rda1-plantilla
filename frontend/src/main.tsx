import React from 'react';
import ReactDOM from 'react-dom/client';
import '@fontsource-variable/instrument-sans/index.css';
import App from './App';
import { warmUpApi } from './api/warm-up';
import './styles/index.css';

// The API scales to zero on Azure: wake it up while the app boots, without the wake-up banner.
warmUpApi();

ReactDOM.createRoot(document.getElementById('root') as HTMLElement).render(
  <React.StrictMode>
    <App />
  </React.StrictMode>
);
