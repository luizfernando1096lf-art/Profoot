class_name PlayerNameDatabase
extends RefCounted

static var names: Dictionary = {
	"Brazil": { "first_names": ["João", "Gabriel", "Lucas", "Matheus", "Pedro", "Rafael", "Felipe", "Gustavo", "Thiago", "Bruno", "Diego", "Leandro", "Marcos", "Paulo", "Carlos", "Alexandre", "André", "Eduardo", "Fernando", "Marcelo", "Ricardo", "Rodrigo", "Vinicius", "Luis", "Antonio", "Fabio", "Igor", "Caio", "Vitor", "Renato"], "last_names": ["Silva", "Santos", "Oliveira", "Souza", "Costa", "Pereira", "Ferreira", "Rodrigues", "Almeida", "Lima", "Barbosa", "Carvalho", "Gomes", "Ribeiro", "Araújo", "Martins", "Moreira", "Nascimento", "Rocha", "Teixeira", "Cardoso", "Dias", "Fernandes", "Monteiro", "Pinto", "Mendes", "Borges", "Cavalcanti", "Correia", "Campos"] },
	"Argentina": { "first_names": ["Lautaro", "Matías", "Nicolás", "Emiliano", "Julián", "Lucas", "Facundo", "Gonzalo", "Leandro", "Pablo", "Federico", "Ángel", "Rodrigo", "Marcos", "Juan", "Alejandro", "Diego", "Sergio", "Mauro", "Lionel", "Cristian", "Franco", "Agustín", "Maximiliano", "Walter", "Darío", "Alan", "Luciano", "Jorge", "Ezequiel"], "last_names": ["Martínez", "González", "Rodríguez", "Fernández", "López", "García", "Pérez", "Romero", "Díaz", "Torres", "Álvarez", "Ruiz", "Gómez", "Moreno", "Acosta", "Medina", "Castillo", "Sosa", "Ortiz", "Morales", "Ramos", "Herrera", "Pereyra", "Silva", "Molina", "Cruz", "Flores", "Navarro", "Rojas", "Domínguez"] },
	"Uruguay": { "first_names": ["Federico", "Facundo", "Nahuel", "Diego", "Matías", "Lucas", "Rodrigo", "Santiago", "Agustín", "Emiliano", "Franco", "Marcos", "Bruno", "Gonzalo", "Martín", "Manuel", "Joaquín", "Nicolás", "Sebastián", "Kevin"], "last_names": ["Suárez", "Godín", "Cavani", "Giménez", "Torreira", "Valverde", "Aramburu", "Bentancur", "Vecino", "Coates", "Laxalt", "De Arrascaeta", "Olivera", "Pereira", "Rodríguez", "Silva", "Martínez", "González", "Fernández", "Pérez"] },
	"England": { "first_names": ["Harry", "Jack", "James", "Oliver", "George", "William", "Thomas", "Daniel", "Samuel", "Joseph", "David", "Michael", "Alexander", "Ryan", "Luke", "Benjamin", "Jacob", "Charlie", "Edward", "Henry", "Lewis", "Jamie", "Aaron", "Joshua", "Nathan", "Callum", "Kyle", "John", "Robert", "Ashley"], "last_names": ["Smith", "Johnson", "Williams", "Brown", "Jones", "Taylor", "Davies", "Wilson", "Evans", "Thomas", "Walker", "Wright", "Clark", "Hall", "Green", "Baker", "Hill", "Scott", "Adams", "Moore", "Mitchell", "Carter", "Cook", "Bailey", "Reed", "Cooper", "Morgan", "Ward", "Phillips", "Price"] },
	"Spain": { "first_names": ["Álvaro", "Alejandro", "Carlos", "Daniel", "David", "Francisco", "Hugo", "Javier", "Jorge", "José", "Manuel", "Marcos", "Martín", "Miguel", "Pablo", "Pedro", "Rafael", "Raúl", "Sergio", "Víctor", "Adrián", "Alberto", "Álex", "Andrés", "Antonio", "César", "Diego", "Enrique", "Fernando", "Gabriel"], "last_names": ["García", "Rodríguez", "Martínez", "López", "Sánchez", "González", "Pérez", "Gómez", "Fernández", "Ruiz", "Díaz", "Torres", "Jiménez", "Moreno", "Muñoz", "Álvarez", "Romero", "Alonso", "Navarro", "Gutiérrez", "Molina", "Ortiz", "Domínguez", "Ramos", "Gil", "Ramírez", "Serrano", "Castro", "Blanco", "Suárez"] },
	"Germany": { "first_names": ["Leon", "Felix", "Lukas", "Maximilian", "Jonas", "Tim", "Niklas", "Finn", "Noah", "Elias", "Julian", "Moritz", "Luis", "Paul", "Luca", "Fabian", "Simon", "Philipp", "Christian", "Thomas", "Benjamin", "Florian", "Kai", "Jan", "Marcel", "Tobias", "Alexander", "Daniel", "Lars", "Sven"], "last_names": ["Müller", "Schmidt", "Schneider", "Fischer", "Weber", "Wagner", "Becker", "Hoffmann", "Schäfer", "Koch", "Bauer", "Richter", "Klein", "Wolf", "Schröder", "Neumann", "Schwarz", "Zimmermann", "Braun", "Krüger", "Hofmann", "Hartmann", "Lange", "Schmitt", "Werner", "Schmitz", "Krause", "Meier", "Engel", "Vogt"] },
	"Italy": { "first_names": ["Alessandro", "Andrea", "Antonio", "Davide", "Fabio", "Federico", "Francesco", "Giovanni", "Giuseppe", "Leonardo", "Lorenzo", "Luca", "Marco", "Matteo", "Mattia", "Michele", "Nicolò", "Paolo", "Riccardo", "Roberto", "Salvatore", "Simone", "Stefano", "Tommaso", "Valerio", "Vincenzo", "Alessio", "Daniele", "Emanuele", "Gabriele"], "last_names": ["Rossi", "Russo", "Ferrari", "Esposito", "Bianchi", "Romano", "Colombo", "Ricci", "Marino", "Greco", "Bruno", "Gallo", "Conti", "Costa", "Mancini", "Barbieri", "Fontana", "Rinaldi", "Caruso", "Moretti", "De Luca", "Grassi", "Palmieri", "Giordano", "Rizzi", "Monti", "Cattaneo", "Fabbri", "Marchetti", "Orsini"] },
	"France": { "first_names": ["Antoine", "Kylian", "Lucas", "Raphaël", "Olivier", "Hugo", "Paul", "Nicolas", "Clément", "Adrien", "Alexandre", "Maxime", "Jules", "Théo", "Moussa", "Benoît", "Mathieu", "Florian", "Quentin", "Jordan", "Cédric", "Romain", "Pierre", "Jean", "Ludovic", "Sébastien", "Damien", "Jérémy", "Mickaël", "Loïc"], "last_names": ["Martin", "Bernard", "Dubois", "Thomas", "Robert", "Richard", "Petit", "Durand", "Leroy", "Moreau", "Simon", "Laurent", "Lefebvre", "Michel", "Garcia", "David", "Bertrand", "Roux", "Vincent", "Fournier", "Morel", "Girard", "André", "Mercier", "Dupont", "Lambert", "Bonnet", "François", "Martinez", "Legrand"] },
	"Netherlands": { "first_names": ["Daan", "Levi", "Sem", "Luca", "Bram", "Milan", "Jesse", "Thomas", "Tim", "Niels", "Ryan", "Lars", "Jasper", "Sander", "Ruben", "Wout", "Dennis", "Jeroen", "Stefan", "Patrick", "Martijn", "Bas", "Joost", "Wesley", "Donny", "Frenkie", "Matthijs", "Daley", "Memphis", "Virgil"], "last_names": ["de Jong", "van Dijk", "de Vries", "Bakker", "Visser", "Smit", "Meijer", "Dijkstra", "de Boer", "Bos", "Vermeer", "Prins", "Hendriks", "Kok", "Dekker", "Vos", "van der Heijden", "Groot", "Kuipers", "Peters", "Jacobs", "Mulder", "van Beek", "Koning", "Willems", "Schouten", "Huisman", "van Leeuwen", "Kramer", "Postma"] },
	"Portugal": { "first_names": ["João", "Gonçalo", "Diogo", "Tiago", "Bernardo", "Rafael", "Francisco", "Miguel", "Pedro", "Rui", "Bruno", "José", "António", "Luís", "Nuno", "André", "Hélder", "Paulo", "Ricardo", "Ruben", "Vítor", "Daniel", "David", "Fábio", "Hugo", "Ivo", "Jorge", "Marco", "Nélson", "Sérgio"], "last_names": ["Silva", "Santos", "Ferreira", "Pereira", "Costa", "Rodrigues", "Martins", "Sousa", "Fernandes", "Gonçalves", "Lopes", "Marques", "Almeida", "Ribeiro", "Pinto", "Carvalho", "Teixeira", "Moreira", "Correia", "Mendes", "Neves", "Gomes", "Brito", "Araújo", "Nunes", "Coelho", "Machado", "Cruz", "Cunha", "Rocha"] },
	"Colombia": { "first_names": ["Santiago", "Juan", "Carlos", "Andrés", "David", "Felipe", "Daniel", "Miguel", "Javier", "Camilo", "Sebastián", "Alejandro", "Diego", "Luis", "Fernando", "Óscar", "Jhon", "Rafael", "Pablo", "Iván", "Wilmar", "Yerry", "Duván", "Róger", "James", "Radamel", "Jackson", "Fredy", "Teófilo", "Víctor"], "last_names": ["Rodríguez", "Martínez", "García", "González", "López", "Pérez", "Sánchez", "Ramírez", "Moreno", "Díaz", "Muñoz", "Álvarez", "Herrera", "Castro", "Jiménez", "Ortiz", "Torres", "Rojas", "Mendoza", "Medina", "Murillo", "Vargas", "Cuéllar", "Arias", "Osorio", "Gutiérrez", "Zapata", "Córdoba", "Valencia", "Restrepo"] },
	"Nigeria": { "first_names": ["Chidi", "Emeka", "Kelechi", "Olusegun", "Tunde", "Kolawole", "Adebayo", "Oluwaseun", "Chinonso", "Uchenna", "Ifeanyi", "Nnamdi", "Chibueze", "Obinna", "Chukwudi", "Abubakar", "Ahmed", "Samuel", "Victor", "William", "Daniel", "Anthony", "Michael", "Peter", "Sunday", "Blessing", "Innocent", "Solomon", "John", "Joseph"], "last_names": ["Okafor", "Nwachukwu", "Okonkwo", "Eze", "Nwosu", "Ugwu", "Onyema", "Ikeji", "Chukwu", "Okafor", "Adebayo", "Balogun", "Ogunleye", "Adeyemi", "Olawale", "Sadiq", "Musa", "Mohammed", "Akinfemiwa", "Obasi", "Igwe", "Nnamdi", "Okeke", "Emenike", "Udeze", "Akpan", "Okoro", "Nwafor", "Okechukwu", "Chibueze"] },
	"Sweden": { "first_names": ["Erik", "Lars", "Karl", "Anders", "Johan", "Mikael", "Per", "Olle", "Nils", "Gustav", "Emil", "Viktor", "Alexander", "Filip", "Oskar", "William", "Elias", "Hugo", "Axel", "Ludvig", "Albin", "Oliver", "Isak", "Malte", "Noah", "Liam", "Lucas", "Oscar", "Viggo", "Adrian"], "last_names": ["Andersson", "Johansson", "Karlsson", "Nilsson", "Eriksson", "Larsson", "Olsson", "Persson", "Svensson", "Gustafsson", "Pettersson", "Jonsson", "Hansson", "Bengtsson", "Jönsson", "Lindberg", "Fransson", "Lindqvist", "Ström", "Berg", "Sandberg", "Björk", "Holmgren", "Lundqvist", "Bergström", "Lindgren", "Lundberg", "Eklund", "Lundin", "Sundberg"] },
	"Croatia": { "first_names": ["Luka", "Ivan", "Mateo", "Mislav", "Andrej", "Josip", "Marko", "Tomislav", "Ivo", "Mario", "Nikola", "Petar", "Stipe", "Ante", "Domagoj", "Filip", "Hrvoje", "Krešimir", "Milan", "Miroslav", "Robert", "Vedran", "Zvonimir", "Duje", "Jure", "Lovre", "Marin", "Roko", "Šime", "Toni"], "last_names": ["Horvat", "Kovačević", "Babić", "Božić", "Marić", "Novak", "Pavić", "Tomić", "Vidović", "Lovrić", "Grgić", "Jurić", "Krznarić", "Petrović", "Radić", "Vuković", "Blažević", "Burić", "Cvijanović", "Franjić", "Ivanković", "Janković", "Kovačić", "Lukić", "Mandžukić", "Modrić", "Perišić", "Rakitić", "Srna", "Vlašić"] },
	"Chile": { "first_names": ["Arturo", "Charles", "Claudio", "Mauricio", "Pablo", "Marcelo", "Gary", "Felipe", "Eduardo", "Álex", "Jorge", "Matías", "Cristopher", "Víctor", "Jean", "Gonzalo", "Francisco", "Luis", "Diego", "Nicolás"], "last_names": ["González", "Muñoz", "Rojas", "Díaz", "Pérez", "Soto", "Contreras", "Silva", "Martínez", "Sepúlveda", "Morales", "Rodríguez", "López", "Fuentes", "Hernández", "Torres", "Araya", "Flores", "Espinoza", "Valenzuela"] },
	"Paraguay": { "first_names": ["Óscar", "Roque", "Salvador", "Derlis", "Cristian", "Richard", "Diego", "Miguel", "Antonio", "Jorge", "Ángel", "Gustavo", "Julio", "Luis", "Marcos"], "last_names": ["González", "Rodríguez", "Martínez", "López", "Pérez", "García", "Benítez", "Villalba", "Sánchez", "Romero", "Ayala", "Cabrera", "Fernández", "Giménez", "Ramírez"] },
	"Belgium": { "first_names": ["Thibaut", "Kevin", "Romelu", "Youri", "Yannick", "Jan", "Toby", "Dries", "Axel", "Thomas", "Eden", "Michy", "Divock", "Leander", "Simon", "Hans", "Pieter", "Wout", "Johan", "Nico"], "last_names": ["Peeters", "Janssens", "Maes", "Jacobs", "Mertens", "Willems", "Claes", "Wouters", "Goossens", "VandenBerg", "Vermeulen", "Dupont", "Lambert", "De Smet", "Vandamme", "De Vos", "Van Dam", "De Clercq", "Van den Broeck", "Van Dijck"] },
	"Senegal": { "first_names": ["Sadio", "Kalidou", "Idrissa", "Ismaïla", "Moussa", "Pape", "Cheikhou", "Abdou", "Mame", "Boulaye", "Mamadou", "Pathé", "Samba", "Aliou", "Habib"], "last_names": ["Mané", "Koulibaly", "Gueye", "Sarr", "Diallo", "Diop", "Ndiaye", "Faye", "Fall", "Bâ", "Cissé", "Sow", "Mbaye", "Thiam", "Diatta"] },
	"Japan": { "first_names": ["Takumi", "Daichi", "Ritsu", "Takehiro", "Wataru", "Junya", "Yuya", "Shinji", "Keisuke", "Hiroki", "Yuto", "Maya", "Genki", "Ryo", "Gaku"], "last_names": ["Minamino", "Kamada", "Doan", "Tomiyasu", "Endo", "Ito", "Osako", "Kagawa", "Honda", "Sakai", "Nagatomo", "Yoshida", "Haraguchi", "Miyaichi", "Shibasaki"] },
	"South Korea": { "first_names": ["Heung-min", "Min-jae", "Kang-in", "Jin-su", "Seung-ho", "Woo-young", "Ui-jo", "Hee-chan", "Hyun-soo", "Young-gwon", "Seung-hyun", "Jae-sung", "In-beom", "Sung-gyu", "Seung-dae"], "last_names": ["Kim", "Lee", "Park", "Choi", "Jeong", "Kang", "Yoon", "Jang", "Hwang", "Son", "Moon", "Bae", "Ryu", "Yoo", "Shin"] },
	"Ecuador": { "first_names": ["Enner", "Pervis", "Moisés", "Jhegson", "Ángel", "Leonardo", "José", "Carlos", "Cristian", "Gonzalo", "Jordy", "Ayrton", "Jeremy", "Joao", "Piero"], "last_names": ["Valencia", "Estupiñán", "Caicedo", "Méndez", "Mena", "Campana", "Preciado", "Gruezo", "Arboleda", "Ramírez", "Palacios", "Arreaga", "Sarmiento", "Ortiz", "Hincapié"] },
	"United States": { "first_names": ["Christian", "Weston", "Tyler", "Giovanni", "Brenden", "Sergiño", "Tim", "Landon", "Clint", "Michael", "Jozy", "DeAndre", "Kellyn", "Paul", "Walker"], "last_names": ["Pulisic", "McKennie", "Adams", "Reyna", "Aaronson", "Dest", "Weah", "Dempsey", "Donovan", "Bradley", "Altidore", "Yedlin", "Acosta", "Arriola", "Zimmerman"] },
	"Morocco": { "first_names": ["Hakim", "Achraf", "Noussair", "Sofyan", "Youssef", "Romain", "Ayoub", "Oussama", "Selim", "Walid", "Mounir", "Adil", "Karim", "Mehdi", "Zakaria"], "last_names": ["Ziyech", "Hakimi", "Mazraoui", "Amrabat", "En-Nesyri", "Saïss", "Bounou", "El Kaabi", "Ait Nasser", "Bencharki", "Lazaar", "El Idrissi", "Benatia", "Harit", "Taarabt"] },
	"Cameroon": { "first_names": ["Vincent", "Eric", "André", "Karl", "Nicolas", "Samuel", "Roger", "Patrick", "Alexandre", "Clinton", "Jean", "Franck", "Stéphane", "Jérôme", "Pierre"], "last_names": ["Aboubakar", "Choupo-Moting", "Onguéné", "Ekambi", "N'Jie", "Eto'o", "Kweuke", "Mbia", "Salli", "N'Jock", "Bassogog", "Anguissa", "Oyongo", "Moukandjo", "Zambo"] },
	"Ivory Coast": { "first_names": ["Franck", "Sébastien", "Nicolas", "Jean", "Maxwel", "Seko", "Christian", "Jérémie", "Wilfried", "Eric", "Didier", "Salomon", "Cheick", "Hamed", "Yannick"], "last_names": ["Kessié", "Haller", "Pépé", "Bailly", "Cornet", "Fofana", "Zaha", "Boga", "Kouamé", "Drogba", "Tioté", "Kalou", "Y. Touré", "Gervinho", "Konaté"] },
	"Ghana": { "first_names": ["Thomas", "André", "Jordan", "Daniel", "Joseph", "Samuel", "Ebenezer", "John", "Emmanuel", "Michael", "Richard", "Asamoah", "Sulley", "Christian", "Jonathan"], "last_names": ["Partey", "Ayew", "Ayew", "Amartey", "Aidoo", "Owusu", "Ofori", "Boye", "Agyemang", "Essien", "Badu", "Gyan", "Muntari", "Atsu", "Wakaso"] }
}

static var nationality_weights: Dictionary = {
	"Brazil": 18.0,
	"Argentina": 7.5,
	"France": 6.5,
	"England": 6.0,
	"Spain": 5.5,
	"Germany": 5.0,
	"Italy": 4.5,
	"Netherlands": 3.5,
	"Portugal": 3.0,
	"Uruguay": 2.5,
	"Colombia": 2.5,
	"Nigeria": 2.0,
	"Belgium": 2.0,
	"Sweden": 1.5,
	"Croatia": 1.5,
	"Chile": 1.5,
	"Paraguay": 1.0,
	"Ecuador": 1.0,
	"Senegal": 1.5,
	"Cameroon": 1.0,
	"Ivory Coast": 1.0,
	"Ghana": 1.0,
	"Morocco": 1.0,
	"Japan": 1.5,
	"South Korea": 1.5,
	"United States": 1.5
}

static var USED_NATIONALITIES: Array[String] = []
static var CUMULATIVE_WEIGHTS: Array[float] = []

static func _init_static():
	USED_NATIONALITIES = []
	CUMULATIVE_WEIGHTS = []
	for nat in nationality_weights:
		USED_NATIONALITIES.append(nat)
	var cum = 0.0
	for nat in USED_NATIONALITIES:
		cum += nationality_weights[nat]
		CUMULATIVE_WEIGHTS.append(cum)

static var _static_init_done = _init_static()

static func random_nationality() -> String:
	var roll = randf() * CUMULATIVE_WEIGHTS[CUMULATIVE_WEIGHTS.size() - 1]
	for i in CUMULATIVE_WEIGHTS.size():
		if roll <= CUMULATIVE_WEIGHTS[i]:
			return USED_NATIONALITIES[i]
	return "Brazil"

static func generate_full_name(nationality: String) -> String:
	var name_set = names.get(nationality)
	if name_set == null:
		name_set = names["Brazil"]
	var first_names: Array = name_set["first_names"]
	var last_names: Array = name_set["last_names"]
	var first = first_names[randi() % first_names.size()]
	var last = last_names[randi() % last_names.size()]
	var has_middle = randf() < 0.35
	if has_middle:
		var second_last = last_names[randi() % last_names.size()]
		return first + " " + second_last + " " + last
	return first + " " + last

static func random_position() -> int:
	var distribution = [0.12, 0.32, 0.32, 0.24]
	var roll = randf()
	var cumulative = 0.0
	for i in distribution.size():
		cumulative += distribution[i]
		if roll <= cumulative:
			return i
	return 2
