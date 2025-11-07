import { LightningElement, track } from 'lwc';
import getAirportsByCode from '@salesforce/apex/AirportService.getAirportsByCode';
import getAirlinesByCountry from '@salesforce/apex/AirlineService.getAirlinesByCountry';

export default class AirportAirlineApp extends LightningElement {
    @track searchKey = '';
    @track airports = [];
    @track selectedAirport;
    @track airlines = [];
    @track filteredAirlines = [];
    @track noAirlinesFound = false;

    // Sorting & filtering
    @track sortedBy = 'name';
    @track sortedDirection = 'asc';
    @track airlineSearch = '';
    @track selectedCountry = '';
    @track countryOptions = [];

    columns = [
        { label: 'Airline Name', fieldName: 'name', type: 'text', sortable: true },
        { label: 'Country', fieldName: 'country', type: 'text', sortable: true },
        { label: 'IATA', fieldName: 'iata', type: 'text', sortable: true },
        { label: 'ICAO', fieldName: 'icao', type: 'text', sortable: true },
        { label: 'Fleet Info', fieldName: 'fleet', type: 'text' }
    ];

    // 🔹 Handle airport search
    handleSearchChange(event) {
        this.searchKey = event.target.value.trim().toUpperCase();

        if (this.searchKey.length === 3) {
            this.fetchAirports();
        } else {
            this.airports = [];
            this.selectedAirport = null;
            this.airlines = [];
            this.filteredAirlines = [];
        }
    }

    // 🔹 Fetch airports
    fetchAirports() {
        getAirportsByCode({ airportCode: this.searchKey })
            .then(result => {
                this.airports = result;
            })
            .catch(error => {
                console.error('Error fetching airports:', error);
                this.airports = [];
            });
    }

    // 🔹 When user selects an airport
    handleAirportSelect(event) {
        const selectedIATA = event.currentTarget.dataset.iata;
        this.selectedAirport = this.airports.find(ap => ap.iata === selectedIATA);
        this.searchKey = this.selectedAirport.name;
        this.airports = [];

        if (this.selectedAirport && this.selectedAirport.country) {
            this.fetchAirlines(this.selectedAirport.country);
        }
    }

    // 🔹 Fetch airlines
    fetchAirlines(country) {
        getAirlinesByCountry({ countryName: country })
            .then(result => {
                this.airlines = result;
                this.filteredAirlines = [...result];
                this.noAirlinesFound = result.length === 0;

                // Extract country options for filter dropdown
                const uniqueCountries = [...new Set(result.map(a => a.country))];
                this.countryOptions = uniqueCountries.map(c => ({ label: c, value: c }));
                this.countryOptions.unshift({ label: 'All', value: '' });
            })
            .catch(error => {
                console.error('Error fetching airlines:', error);
                this.airlines = [];
                this.filteredAirlines = [];
                this.noAirlinesFound = true;
            });
    }

    // 🔹 Search within airlines
    handleAirlineSearch(event) {
        this.airlineSearch = event.target.value.toLowerCase();
        this.applyFilters();
    }

    // 🔹 Filter by country
    handleCountryFilter(event) {
        this.selectedCountry = event.detail.value;
        this.applyFilters();
    }

    // 🔹 Apply search & filter
    applyFilters() {
        let filtered = [...this.airlines];

        // Filter by search keyword
        if (this.airlineSearch) {
            filtered = filtered.filter(a =>
                a.name.toLowerCase().includes(this.airlineSearch)
            );
        }

        // Filter by country
        if (this.selectedCountry) {
            filtered = filtered.filter(a => a.country === this.selectedCountry);
        }

        this.filteredAirlines = filtered;
    }

    // 🔹 Handle sorting
    handleSort(event) {
        this.sortedBy = event.detail.fieldName;
        this.sortedDirection = event.detail.sortDirection;
        this.sortData(this.sortedBy, this.sortedDirection);
    }

    // 🔹 Sort logic
    sortData(field, direction) {
        let sorted = [...this.filteredAirlines];
        sorted.sort((a, b) => {
            let valueA = a[field] ? a[field].toString().toLowerCase() : '';
            let valueB = b[field] ? b[field].toString().toLowerCase() : '';
            return direction === 'asc'
                ? valueA.localeCompare(valueB)
                : valueB.localeCompare(valueA);
        });
        this.filteredAirlines = sorted;
    }
}