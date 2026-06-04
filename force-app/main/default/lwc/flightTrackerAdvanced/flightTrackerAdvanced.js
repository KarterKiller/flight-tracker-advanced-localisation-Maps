import { LightningElement, wire, track } from 'lwc';
import getFlights from '@salesforce/apex/FlightController.getFlights';
import FLIGHT_MAP from '@salesforce/resourceUrl/flightMap';

export default class FlightTrackerAdvanced extends LightningElement {

    allFlights = [];
    @track filteredFlights = [];
    error;

    searchTerm = '';
    selectedCompany = '';
    selectedStatus = '';
    sortedBy = 'FlightNumber__c';
    sortedDirection = 'asc';
    currentPage = 1;
    pageSize = 10;

    statusOptions = [
        { label: 'All statuses', value: '' },
        { label: 'In Flight ✈️', value: 'In Flight ✈️' },
        { label: 'On Ground 🛬', value: 'On Ground 🛬' }
    ];

    get mapUrl() {
        return FLIGHT_MAP;
    }

    @wire(getFlights)
    wiredFlights({ data, error }) {
        if (data) {
            this.allFlights = data.map(flight => ({
                ...flight,
                statusClass: this.computeStatusClass(flight.Status__c),
                rowClass: 'flight-row'
            }));
            this.filteredFlights = this.allFlights;
            this.error = undefined;
            setTimeout(() => this.sendFlightsToMap(), 3000);
        } else if (error) {
            this.error = error;
            this.allFlights = [];
            this.filteredFlights = [];
        }
    }

    connectedCallback() {
    // Attend que l'iframe soit chargée
    setTimeout(() => {
        const iframe = this.template.querySelector('iframe');
        if (iframe) {
            iframe.addEventListener('load', () => {
                setTimeout(() => this.sendFlightsToMap(), 1000);
            });
        }
    }, 500);
}    


    sendFlightsToMap() {
    const iframe = this.template.querySelector('iframe');
    if (iframe && iframe.contentWindow) {
        iframe.contentWindow.postMessage({
            type: 'updateFlights',
            flights: this.filteredFlights
        }, '*');
        console.log('Sent flights to map:', this.filteredFlights.length);
    }
}

    get companyOptions() {
        const companies = [...new Set(this.allFlights
            .map(f => f.Compagny__c)
            .filter(c => c)
        )];
        return [
            { label: 'All companies', value: '' },
            ...companies.map(c => ({ label: c, value: c }))
        ];
    }

    // KPIs
    get totalFlights() { return this.filteredFlights.length; }
    get inFlightCount() {
        return this.filteredFlights.filter(f => f.Status__c && f.Status__c.includes('Flight')).length;
    }
    get onGroundCount() {
        return this.filteredFlights.filter(f => f.Status__c && f.Status__c.includes('Ground')).length;
    }
    get delayedCount() {
        return this.filteredFlights.filter(f => f.Delay__c && f.Delay__c > 0).length;
    }

    // Handlers
    handleSearch(event) {
        this.searchTerm = event.target.value.toLowerCase();
        this.currentPage = 1;
        this.applyFilters();
    }

    handleCompanyFilter(event) {
        this.selectedCompany = event.target.value;
        this.currentPage = 1;
        this.applyFilters();
    }

    handleStatusFilter(event) {
        this.selectedStatus = event.target.value;
        this.currentPage = 1;
        this.applyFilters();
    }

    resetFilters() {
        this.searchTerm = '';
        this.selectedCompany = '';
        this.selectedStatus = '';
        this.currentPage = 1;
        this.filteredFlights = this.allFlights;
        this.sendFlightsToMap();
    }

    applyFilters() {
        this.filteredFlights = this.allFlights.filter(flight => {
            const matchSearch = !this.searchTerm || 
                (flight.FlightNumber__c && 
                 flight.FlightNumber__c.toLowerCase().includes(this.searchTerm));
            const matchCompany = !this.selectedCompany || 
                flight.Compagny__c === this.selectedCompany;
            const matchStatus = !this.selectedStatus || 
                flight.Status__c === this.selectedStatus;
            return matchSearch && matchCompany && matchStatus;
        });
        this.sendFlightsToMap();
    }

    // Sort
    handleSortFlightNumber() {
        this.sortedBy = 'FlightNumber__c';
        this.sortedDirection = this.sortedDirection === 'asc' ? 'desc' : 'asc';
        this.sortFlights();
    }
    handleSortCompany() {
        this.sortedBy = 'Compagny__c';
        this.sortedDirection = this.sortedDirection === 'asc' ? 'desc' : 'asc';
        this.sortFlights();
    }
    handleSortDate() {
        this.sortedBy = 'DepartureDate__c';
        this.sortedDirection = this.sortedDirection === 'asc' ? 'desc' : 'asc';
        this.sortFlights();
    }
    handleSortDelay() {
        this.sortedBy = 'Delay__c';
        this.sortedDirection = this.sortedDirection === 'asc' ? 'desc' : 'asc';
        this.sortFlights();
    }

    sortFlights() {
        const direction = this.sortedDirection === 'asc' ? 1 : -1;
        this.filteredFlights = [...this.filteredFlights].sort((a, b) => {
            const valA = a[this.sortedBy] || '';
            const valB = b[this.sortedBy] || '';
            return valA > valB ? direction : valA < valB ? -direction : 0;
        });
    }

    handleRowClick(event) {
        const flightId = event.currentTarget.dataset.id;
        const flight = this.allFlights.find(f => f.Id === flightId);
        if (flight) {
            const iframe = this.template.querySelector('iframe');
            if (iframe && iframe.contentWindow) {
                iframe.contentWindow.postMessage({
                    type: 'focusFlight',
                    flight: flight
                }, '*');
            }
        }
    }

    computeStatusClass(status) {
        if (!status) return 'status-badge status-unknown';
        if (status.includes('Flight')) return 'status-badge status-flight';
        if (status.includes('Ground')) return 'status-badge status-ground';
        return 'status-badge status-unknown';
    }

    // Pagination
    get paginatedFlights() {
        const start = (this.currentPage - 1) * this.pageSize;
        return this.filteredFlights.slice(start, start + this.pageSize);
    }
    get totalPages() { return Math.ceil(this.filteredFlights.length / this.pageSize) || 1; }
    get isFirstPage() { return this.currentPage === 1; }
    get isLastPage() { return this.currentPage >= this.totalPages; }
    get filteredCount() { return this.filteredFlights.length; }
    get hasFlights() { return this.filteredFlights.length > 0; }
    previousPage() { if (!this.isFirstPage) this.currentPage--; }
    nextPage() { if (!this.isLastPage) this.currentPage++; }
}