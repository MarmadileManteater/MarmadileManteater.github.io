#/bin/bash

in_directory="$1"

if [ "$in_directory" == "" ] || [ "$in_directory" == "--posts" ]
then
  in_directory="$(pwd)/src"
fi

out_directory="$2"

if [ "$out_directory" == "" ] || [ "$out_directory" == "--posts" ]
then
  out_directory="$(pwd)/out"
fi

web_path=$(echo "$out_directory" | sed "s@$(pwd)/out@@g")

# whether or not to build post files
posts=0

if [ "$(echo $@ | grep -o "\--posts")" != "" ]
then
  posts=1
fi

# whether or not to build rss feed
rss=1

if [ "$(echo $@ | grep -o "\--no-rss")" != "" ]
then
  rss=0
fi


bash ./scripts/inject_css.sh $in_directory/index.html $out_directory/index.html

sed -i "s@{{ SITE_URL }}@$SITE_URL@g" $out_directory/index.html &> /dev/null

sed -i "s@</head>@  <link type=\"application/atom+xml\" rel=\"alternate\" href=\"$SITE_URL/rss.xml\" title=\"a collection of dumb little articles i wrote for my stupid little website\" />\n  </head>@g" $out_directory/index.html &> /dev/null

sed -i "s@href=\"./@href=\"$web_path/@g" $out_directory/index.html &> /dev/null


bash ./scripts/handle_imports.sh "$(cat $out_directory/index.html)" "$in_directory" > $out_directory/index.html

if [ -d "$in_directory/images" ]
then
  cp -r $in_directory/images $out_directory
fi

if [ -d "$in_directory/music" ]
then
  cp -r $in_directory/music $out_directory
fi


if [ $posts -eq 1 ]
then
  if [ -d $in_directory/posts ]
  then
    post_directories=$(ls $in_directory/posts)
    for post_directory in ${post_directories[@]}
    do
      if [ -d "$in_directory/posts/$post_directory" ]
      then
        bash ./scripts/build.sh $in_directory/posts/$post_directory $out_directory/$post_directory --posts --no-rss
        echo "Built $post_directory!"
      fi
    done
  fi
  if [ $rss -eq 1 ]
  then
    bash ./scripts/build_rss_feed.sh > $out_directory/rss.xml
    echo "Built RSS feed!"
  fi
fi