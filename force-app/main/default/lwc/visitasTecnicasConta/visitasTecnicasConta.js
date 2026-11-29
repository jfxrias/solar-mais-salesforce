import { LightningElement, api, wire } from 'lwc';
import getVisitasPorConta from '@salesforce/apex/VisitasContaController.getVisitasPorConta';

const COLUMNS = [
    {
        label: 'Visita',
        fieldName: 'recordUrl',
        type: 'url',
        typeAttributes: {
            label: { fieldName: 'Name' },
            target: '_self'
        }
    },
    {
        label: 'Data',
        fieldName: 'Data_da_visita__c',
        type: 'date-local',
        typeAttributes: {
            day: '2-digit',
            month: '2-digit',
            year: 'numeric'
        }
    },
    { label: 'Imóvel', fieldName: 'Tipo_de_Im_vel__c', type: 'text' },
    { label: 'Consumo (kWh)', fieldName: 'Consumo_mensal_kWh__c', type: 'number' },
    { label: 'Status', fieldName: 'Status__c', type: 'text' },
    {
        label: 'Valor Estimado',
        fieldName: 'Valor_estimado_R__c',
        type: 'currency',
        typeAttributes: { currencyCode: 'BRL' }
    }
];

export default class VisitasTecnicasConta extends LightningElement {
    @api recordId;

    columns = COLUMNS;
    visitas = [];
    totalEstimado = 0;
    erro;

    @wire(getVisitasPorConta, { contaId: '$recordId' })
    wiredVisitas({ data, error }) {
        if (data) {
            this.visitas = data.map((item) => ({
                ...item,
                recordUrl: `/${item.Id}`
            }));
            this.totalEstimado = data.reduce(
                (acc, item) => acc + (Number(item.Valor_estimado_R__c) || 0),
                0
            );
            this.erro = undefined;
        } else if (error) {
            this.visitas = [];
            this.totalEstimado = 0;
            this.erro = error?.body?.message || 'Erro ao carregar visitas técnicas.';
        }
    }

    get totalVisitas() {
        return this.visitas.length;
    }

    get temVisitas() {
        return this.visitas.length > 0;
    }
}