# login yourpassword
function login() {
	local mysql_bin="/usr/local/mysql/bin/mysql"

	if [ ! -x "$mysql_bin" ]; then
		echo "Error: MySQL binary not found at $mysql_bin" >&2
		return 1
	fi

	if [ -z "$1" ]; then
		"$mysql_bin" -u root -p
	else
		"$mysql_bin" -u root -p"$1"
	fi
}

# output eyu_assignment1 WITHOUT EXTENSION
# function output() {
# 	cd
# 	source ./mysql-userdefaults.txt
# 	echo $week/$1
# 	echo $mysqlpassword
# 	# login $mysqlpassword
# 	cd /usr/local/mysql/bin
# 	# ./mysql -u root -p$mysqlpassword -e "tee $week/$1.txt source $week/$1.sql"
# 	./mysql -u root -p$mysqlpassword << MY_QUERY
# 		tee $week/$1.txt
# 		source $week/$1.sql
# 		# SQL_QUERY N
# 		exit
# 	MY_QUERY
# }

# defpath rootfolder mysqlpassword
# function defpath() {
# 	if [ ! -f /usr/local/mysql/bin/mysql-userdefaults.txt ]; then
#     	echo "file not found"
# 		cd
# 		echo week=$1 > mysql-userdefaults.txt
# 		echo mysqlpassword=$2 >> mysql-userdefaults.txt
# 	fi
# }