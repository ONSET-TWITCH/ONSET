Pod::Spec.new do |s|
  s.name = 'AmazonIVSPlayer'
  s.version = '1.57.0'
  s.summary = 'Amazon IVS Player SDK'
  s.homepage = 'https://docs.aws.amazon.com/ivs/'
  s.license = { :type => 'Commercial', :text => 'https://aws.amazon.com/service-terms/' }
  s.author = 'Amazon Web Services'
  s.platform = :ios, '15.0'
  s.source = {
    :http => 'https://player.live-video.net/1.57.0/AmazonIVSPlayer.xcframework.zip',
    :sha256 => 'a848cb36f59d5d19f11456913d7a8c035fb118a7f3a0a4e12230e2e534970430',
  }
  s.vendored_frameworks = 'AmazonIVSPlayer.xcframework'
end
